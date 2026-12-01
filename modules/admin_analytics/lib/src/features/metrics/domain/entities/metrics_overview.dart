import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:equatable/equatable.dart';

/// Whether the attendance of an event was recorded (BRQ-06 §4.7).
enum MetricsRecordingStatus { pending, recorded, notRecorded }

/// Which block a CSV holds (BRQ-13 S8 step 5).
enum MetricsExportBlock { weekly, events }

/// The filters of the per-event tables (BRQ-13 S8 step 2). A null value
/// does not narrow.
class MetricsFilters extends Equatable {
  const MetricsFilters({this.eventType, this.categoryId, this.recordingStatus});

  final AnalyticsEventType? eventType;
  final String? categoryId;
  final MetricsRecordingStatus? recordingStatus;

  bool get isEmpty =>
      eventType == null && categoryId == null && recordingStatus == null;

  MetricsFilters copyWith({
    AnalyticsEventType? eventType,
    bool clearEventType = false,
    String? categoryId,
    bool clearCategory = false,
    MetricsRecordingStatus? recordingStatus,
    bool clearRecordingStatus = false,
  }) => MetricsFilters(
    eventType: clearEventType ? null : (eventType ?? this.eventType),
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    recordingStatus: clearRecordingStatus
        ? null
        : (recordingStatus ?? this.recordingStatus),
  );

  @override
  List<Object?> get props => [eventType, categoryId, recordingStatus];
}

/// Weekly Attended Participations of one week as the server counts it
/// (BRQ-06 R7). The client adds nothing up.
class WeeklyMetric extends Equatable {
  const WeeklyMetric({required this.weekStart, required this.attended});

  /// The Monday of the week (a date, Asia/Almaty).
  final DateTime weekStart;
  final int attended;

  @override
  List<Object?> get props => [weekStart, attended];
}

/// One event of the period with the numbers of the formulas (BRQ-13 S8
/// step 3). The event id is the only identifier (R14, AC19).
class EventMetric extends Equatable {
  const EventMetric({
    required this.eventId,
    required this.type,
    required this.category,
    required this.startAt,
    required this.recordingStatus,
    required this.participantRecords,
    required this.confirmations,
    required this.attendanceRatePercent,
    required this.participantsAtStart,
    required this.capacity,
    required this.fillRatePercent,
  });

  final String eventId;
  final AnalyticsEventType type;
  final AnalyticsCategory category;
  final DateTime startAt;
  final MetricsRecordingStatus recordingStatus;
  final int participantRecords;
  final int? confirmations;

  /// Null is "n/a" (no confirmations) or a not recorded event.
  final int? attendanceRatePercent;
  final int? participantsAtStart;
  final int capacity;
  final int? fillRatePercent;

  @override
  List<Object?> get props => [
    eventId,
    type,
    category,
    startAt,
    recordingStatus,
    participantRecords,
    confirmations,
    attendanceRatePercent,
    participantsAtStart,
    capacity,
    fillRatePercent,
  ];
}

class WeeklyMetricsPage extends Equatable {
  const WeeklyMetricsPage({
    required this.items,
    required this.lastRecalculatedAt,
  });

  final List<WeeklyMetric> items;

  /// When the server last recalculated the figures (BRQ-13 S8 step 4).
  final DateTime? lastRecalculatedAt;

  @override
  List<Object?> get props => [items, lastRecalculatedAt];
}

class EventMetricsPage extends Equatable {
  const EventMetricsPage({
    required this.items,
    required this.lastRecalculatedAt,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<EventMetric> items;
  final DateTime? lastRecalculatedAt;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [
    items,
    lastRecalculatedAt,
    page,
    totalPages,
    totalItems,
  ];
}

/// The first load of the metrics screen: the weeks and the first page of
/// events, with what the signed-in role may do.
class MetricsOverview extends Equatable {
  const MetricsOverview({
    required this.weekly,
    required this.events,
    required this.access,
  });

  final WeeklyMetricsPage weekly;
  final EventMetricsPage events;
  final AnalyticsAccess access;

  /// The later of the two recalculation times.
  DateTime? get lastRecalculatedAt {
    final a = weekly.lastRecalculatedAt;
    final b = events.lastRecalculatedAt;
    if (a == null) return b;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }

  @override
  List<Object?> get props => [weekly, events, access];
}

/// What a CSV export of one block asks for: the same period and filters as
/// the screen (BRQ-13 S8 step 5).
class MetricsExportRequest extends Equatable {
  const MetricsExportRequest({
    required this.block,
    required this.from,
    required this.to,
    this.filters = const MetricsFilters(),
  });

  final MetricsExportBlock block;
  final String from;
  final String to;
  final MetricsFilters filters;

  @override
  List<Object?> get props => [block, from, to, filters];
}
