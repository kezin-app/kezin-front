// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/features/metrics/data/datasources/metrics_remote_data_source.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/datasources/fake_analytics_category_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/fakes/fake_analytics_server.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the metrics operations until the analytics backend
/// serves them. It plays the server: 48 events over the last 140 days with
/// the numbers of the formulas of BRQ-06 R7-R9 worked out here (the client
/// shows them as returned), the weeks they fall in, the filters, paging and
/// the CSV; it refuses a range over 400 days (`ANALYTICS_RANGE_INVALID`) and
/// the roles of the contract (Support and, for the export, a moderator).
/// Every figure is an aggregate: the event id is the only identifier (BRQ-13
/// R14, AC19).
class FakeMetricsRemoteDataSource implements MetricsRemoteDataSource {
  FakeMetricsRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeMetricsRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const weeklyOp = 'metrics.weekly';
  static const eventsOp = 'metrics.events';
  static const exportOp = 'metrics.export';

  static const _weeklyPath = '/v1/admin/analytics/metrics/weekly';
  static const _eventsPath = '/v1/admin/analytics/metrics/events';
  static const _exportPath = '/v1/admin/analytics/metrics/export';

  /// The number of events of the seed.
  static const seededEvents = 48;

  List<AdminAnalyticsEventMetric> _events() {
    final now = _now().toUtc();
    const categories = FakeAnalyticsCategoryRemoteDataSource.seededCategories;
    return [
      for (var i = 0; i < seededEvents; i++)
        _event(i, now, categories[i % categories.length]),
    ];
  }

  AdminAnalyticsEventMetric _event(
    int i,
    DateTime now,
    AnalyticsCategory category,
  ) {
    final startAt = DateTime.utc(
      now.year,
      now.month,
      now.day,
      10 + (i % 6),
    ).subtract(Duration(days: 1 + i * 3));
    final capacity = 6 + (i % 7) * 2;
    final status = i % 9 == 4
        ? RecordingStatus.notRecorded
        : (i == 0 ? RecordingStatus.pending : RecordingStatus.recorded);
    final recorded = status == RecordingStatus.recorded;
    final confirmations = !recorded
        ? null
        : (i % 8 == 5 ? 0 : capacity - 1 - (i % 3));
    final records = !recorded || confirmations == null
        ? 0
        : (confirmations - (i % 3 == 1 ? 1 : 0)).clamp(0, confirmations);
    final atStart = recorded
        ? (capacity - 1 - (i % 4)).clamp(0, capacity)
        : null;
    return AdminAnalyticsEventMetric(
      eventId:
          '00000000-0000-4000-8000-${(1000 + i).toString().padLeft(12, '0')}',
      type: i % 3 == 0 ? EventType.private : EventType.public,
      category: CatalogItem(id: category.id, name: category.name),
      startAt: startAt,
      recordingStatus: status,
      participantRecords: records,
      confirmations: confirmations,
      attendanceRatePercent: confirmations == null || confirmations == 0
          ? null
          : (records * 100 / confirmations).round(),
      participantsAtStart: atStart,
      capacity: capacity,
      fillRatePercent: atStart == null
          ? null
          : (atStart * 100 / capacity).round(),
      updatedAt: now.subtract(const Duration(hours: 2)),
    );
  }

  List<AdminAnalyticsEventMetric> _filtered({
    required DateTime from,
    required DateTime to,
    EventType? eventType,
    String? categoryId,
    RecordingStatus? recordingStatus,
  }) {
    return [
      for (final event in _events())
        if (!FakeAnalyticsServer.almatyDate(event.startAt).isBefore(from) &&
            !FakeAnalyticsServer.almatyDate(event.startAt).isAfter(to) &&
            (eventType == null || event.type == eventType) &&
            (categoryId == null || event.category.id == categoryId) &&
            (recordingStatus == null ||
                event.recordingStatus == recordingStatus))
          event,
    ]..sort((a, b) => b.startAt.compareTo(a.startAt));
  }

  DateTime get _recalculatedAt =>
      _now().toUtc().subtract(const Duration(hours: 2));

  @override
  Future<AdminAnalyticsWeeklyMetricPageResponse> listWeekly({
    required String from,
    required String to,
    required int limit,
  }) async {
    await _wait(weeklyOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _weeklyPath,
      FakeAnalyticsServer.readers,
    );
    final range = FakeAnalyticsServer.range(_weeklyPath, from, to);
    final weeks = _weeks(range.from, range.to);
    final items = weeks.take(limit).toList();
    return AdminAnalyticsWeeklyMetricPageResponse(
      items: items,
      lastRecalculatedAt: items.isEmpty ? null : _recalculatedAt,
      pagination: PaginationMeta(
        page: 1,
        limit: limit,
        totalItems: weeks.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  /// Weekly Attended Participations: the participant records of the recorded
  /// events of the week plus the Organizer's automatic record of each
  /// (BRQ-06 R7); newest week first.
  List<AdminAnalyticsWeeklyMetric> _weeks(DateTime from, DateTime to) {
    final totals = <DateTime, int>{};
    for (final event in _filtered(
      from: from,
      to: to,
      recordingStatus: RecordingStatus.recorded,
    )) {
      final monday = FakeAnalyticsServer.mondayOf(
        FakeAnalyticsServer.almatyDate(event.startAt),
      );
      totals[monday] = (totals[monday] ?? 0) + event.participantRecords + 1;
    }
    final weeks = totals.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final monday in weeks)
        AdminAnalyticsWeeklyMetric(
          weekStart: _date(monday),
          weeklyAttendedParticipations: totals[monday] ?? 0,
          updatedAt: _recalculatedAt,
        ),
    ];
  }

  @override
  Future<AdminAnalyticsEventMetricPageResponse> listEvents({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    EventType? eventType,
    String? categoryId,
    RecordingStatus? recordingStatus,
  }) async {
    await _wait(eventsOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _eventsPath,
      FakeAnalyticsServer.readers,
    );
    final range = FakeAnalyticsServer.range(_eventsPath, from, to);
    final filtered = _filtered(
      from: range.from,
      to: range.to,
      eventType: eventType,
      categoryId: categoryId,
      recordingStatus: recordingStatus,
    );
    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminAnalyticsEventMetricPageResponse(
      items: filtered.skip((page - 1) * limit).take(limit).toList(),
      lastRecalculatedAt: filtered.isEmpty ? null : _recalculatedAt,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: filtered.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<String> exportCsv({
    required AdminAnalyticsExportMetricsBlock block,
    required String from,
    required String to,
    EventType? eventType,
    String? categoryId,
  }) async {
    await _wait(exportOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _exportPath,
      FakeAnalyticsServer.admins,
    );
    final range = FakeAnalyticsServer.range(_exportPath, from, to);
    const cell = FakeAnalyticsServer.csvCell;
    switch (block) {
      case AdminAnalyticsExportMetricsBlock.weekly:
        return [
          'week_start,weekly_attended_participations',
          for (final week in _weeks(range.from, range.to))
            '${week.weekStart},${week.weeklyAttendedParticipations}',
        ].join('\n');
      case AdminAnalyticsExportMetricsBlock.events:
        return [
          [
            'event_id,type,category,start_date,recording_status',
            'participant_records,confirmations,attendance_rate',
            'participants_at_start,capacity,fill_rate',
          ].join(','),
          for (final e in _filtered(
            from: range.from,
            to: range.to,
            eventType: eventType,
            categoryId: categoryId,
          ))
            [
              e.eventId,
              e.type.value,
              cell(e.category.name),
              _date(FakeAnalyticsServer.almatyDate(e.startAt)),
              e.recordingStatus.value,
              e.participantRecords,
              e.confirmations ?? '',
              e.attendanceRatePercent ?? 'n/a',
              e.participantsAtStart ?? '',
              e.capacity,
              e.fillRatePercent ?? '',
            ].join(','),
        ].join('\n');
    }
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
