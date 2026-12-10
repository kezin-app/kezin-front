import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/features/metrics/data/datasources/fake_metrics_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/analytics_fixtures.dart';

class _Session implements AdminStaffSessionContract {
  _Session(this.role);

  final AdminStaffRole role;

  @override
  AdminCurrentStaff? get currentStaff => staffOf(role);

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges => const Stream.empty();
}

String? _errorCode(Object? error) {
  if (error is! DioException) return null;
  final body = error.response?.data;
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

void main() {
  FakeMetricsRemoteDataSource sourceOf(AdminStaffRole role) =>
      FakeMetricsRemoteDataSource.withClock(() => fixtureNow, _Session(role));

  const from = '2026-09-01';
  const to = '2026-11-27';

  group('FakeMetricsRemoteDataSource', () {
    test('lists the weeks with the participant records and the Organizer '
        'records of the recorded events', () async {
      final response = await sourceOf(
        AdminStaffRole.admin,
      ).listWeekly(from: from, to: to, limit: 100);
      final events = await sourceOf(AdminStaffRole.admin).listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 100,
        recordingStatus: RecordingStatus.recorded,
      );

      expect(response.items, isNotEmpty);
      final expected = events.items.fold<int>(
        0,
        (sum, e) => sum + e.participantRecords + 1,
      );
      final actual = response.items.fold<int>(
        0,
        (sum, w) => sum + w.weeklyAttendedParticipations,
      );
      expect(actual, expected);
      expect(response.lastRecalculatedAt, isNotNull);
    });

    test('works the rates of the formulas: n/a without confirmations, no '
        'rate for a not recorded event', () async {
      final response = await sourceOf(AdminStaffRole.moderator).listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 100,
      );

      final zero = response.items.where((e) => e.confirmations == 0);
      expect(zero, isNotEmpty);
      expect(zero.every((e) => e.attendanceRatePercent == null), isTrue);
      final notRecorded = response.items.where(
        (e) => e.recordingStatus == RecordingStatus.notRecorded,
      );
      expect(notRecorded, isNotEmpty);
      expect(
        notRecorded.every(
          (e) => e.attendanceRatePercent == null && e.fillRatePercent == null,
        ),
        isTrue,
      );
      for (final e in response.items.where(
        (e) => (e.confirmations ?? 0) > 0,
      )) {
        expect(
          e.attendanceRatePercent,
          (e.participantRecords * 100 / (e.confirmations ?? 1)).round(),
        );
      }
    });

    test('narrows by type, category and recording status and pages', () async {
      final source = sourceOf(AdminStaffRole.admin);
      final all = await source.listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 100,
      );
      final privateOnly = await source.listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 100,
        eventType: EventType.private,
      );
      final category = all.items.first.category.id;
      final byCategory = await source.listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 100,
        categoryId: category,
      );
      final paged = await source.listEvents(
        from: from,
        to: to,
        pageNumber: 2,
        limit: 10,
      );

      expect(privateOnly.items, isNotEmpty);
      expect(privateOnly.items.every((e) => e.type == EventType.private), true);
      expect(byCategory.items.every((e) => e.category.id == category), isTrue);
      expect(byCategory.items.length, lessThan(all.items.length));
      expect(paged.pagination.page, 2);
      expect(paged.items.length, 10);
      expect(paged.pagination.totalItems, all.items.length);
    });

    test('an event row holds the event id and no person', () async {
      final response = await sourceOf(AdminStaffRole.admin).listEvents(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 5,
      );

      final keys = response.items.first.toJson().keys.toSet();
      expect(keys, {
        'event_id',
        'type',
        'category',
        'start_at',
        'recording_status',
        'participant_records',
        'confirmations',
        'attendance_rate_percent',
        'participants_at_start',
        'capacity',
        'fill_rate_percent',
        'updated_at',
      });
    });

    test(
      'a period over 400 days, or backwards, is ANALYTICS_RANGE_INVALID',
      () async {
        final source = sourceOf(AdminStaffRole.admin);

        Object? tooLong;
        try {
          await source.listWeekly(from: '2025-01-01', to: to, limit: 100);
        } on Object catch (error) {
          tooLong = error;
        }
        Object? backwards;
        try {
          await source.listEvents(
            from: to,
            to: from,
            pageNumber: 1,
            limit: 10,
          );
        } on Object catch (error) {
          backwards = error;
        }

        expect(_errorCode(tooLong), 'ANALYTICS_RANGE_INVALID');
        expect(_errorCode(backwards), 'ANALYTICS_RANGE_INVALID');
      },
    );

    test('Support is forbidden, and so is a moderator exporting', () async {
      Object? support;
      try {
        await sourceOf(
          AdminStaffRole.support,
        ).listWeekly(from: from, to: to, limit: 100);
      } on Object catch (error) {
        support = error;
      }
      Object? moderator;
      try {
        await sourceOf(AdminStaffRole.moderator).exportCsv(
          block: AdminAnalyticsExportMetricsBlock.weekly,
          from: from,
          to: to,
        );
      } on Object catch (error) {
        moderator = error;
      }

      expect(_errorCode(support), 'FORBIDDEN');
      expect(_errorCode(moderator), 'FORBIDDEN');
    });

    test('the CSV has the columns of the screen and nothing else', () async {
      final source = sourceOf(AdminStaffRole.admin);

      final weekly = await source.exportCsv(
        block: AdminAnalyticsExportMetricsBlock.weekly,
        from: from,
        to: to,
      );
      final events = await source.exportCsv(
        block: AdminAnalyticsExportMetricsBlock.events,
        from: from,
        to: to,
      );

      expect(
        weekly.split('\n').first,
        'week_start,weekly_attended_participations',
      );
      expect(
        events.split('\n').first,
        'event_id,type,category,start_date,recording_status,'
        'participant_records,confirmations,attendance_rate,'
        'participants_at_start,capacity,fill_rate',
      );
      expect(events.split('\n').length, greaterThan(10));
      expect(events, contains('n/a'));
      for (final line in events.split('\n').skip(1)) {
        expect(line.split(',').length, 11);
      }
    });
  });
}
