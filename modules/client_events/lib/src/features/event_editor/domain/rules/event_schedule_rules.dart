import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';

/// The rules of the «Когда» sheet (BRQ-04 R2, R18, R19, A3, AC2, AC24,
/// AC25), pure and testable. Dates and times are Almaty wall-clock values.
abstract final class EventScheduleRules {
  /// The end is prefilled this long after the start (R19).
  static const prefill = Duration(hours: 2);

  /// How far ahead the calendar offers days: a typed date never needs more,
  /// since it resolves to the nearest future one.
  static const horizonDays = 365;

  /// A leap day is at most this many years away.
  static const _leapSpan = 8;

  /// The date of a typed day and month: the nearest one that is not before
  /// [notBefore] (R18, AC24). 29.02 resolves to the next leap year. Null for
  /// a day no month has (31.04).
  static DateTime? resolveDate(
    int day,
    int month, {
    required DateTime notBefore,
  }) {
    final floor = DateTime(notBefore.year, notBefore.month, notBefore.day);
    for (var year = floor.year; year <= floor.year + _leapSpan; year++) {
      final candidate = DateTime(year, month, day);
      // A day the month does not have rolls over to the next month.
      final exists = candidate.month == month && candidate.day == day;
      if (exists && !candidate.isBefore(floor)) return candidate;
    }
    return null;
  }

  /// [current] after [change], with the end prefilled (R19) and the checks
  /// against [now] (a UTC instant).
  static EventSchedule apply(
    EventSchedule current,
    EventScheduleChange change, {
    required DateTime now,
  }) {
    final today = _dateOf(almatyWallTime(now));
    var startDate = current.startDate;
    var startTime = current.startTime;
    var endDate = current.endDate;
    var endTime = current.endTime;
    switch (change) {
      case ScheduleLoaded(:final startAt, :final endAt):
        final start = startAt == null ? null : almatyWallTime(startAt);
        final end = endAt == null ? null : almatyWallTime(endAt);
        startDate = start == null ? null : _dateOf(start);
        startTime = start == null ? null : DraftClock(start.hour, start.minute);
        endDate = end == null ? null : _dateOf(end);
        endTime = end == null ? null : DraftClock(end.hour, end.minute);
      case ScheduleDateTyped(:final end, :final day, :final month):
        final date = day == null || month == null
            ? null
            : resolveDate(
                day,
                month,
                notBefore: end ? (startDate ?? today) : today,
              );
        if (end) {
          endDate = date;
        } else {
          startDate = date;
        }
      case ScheduleDatePicked(:final end, :final date):
        if (end) {
          endDate = _dateOf(date);
        } else {
          startDate = _dateOf(date);
        }
      case ScheduleTimeSet(:final end, :final time):
        if (end) {
          endTime = time;
        } else {
          startTime = time;
        }
    }

    var startWall = _wall(startDate, startTime);
    final startChanged = change is! ScheduleLoaded && !_isEnd(change);
    if (startChanged &&
        startWall != null &&
        endDate == null &&
        endTime == null) {
      final prefilled = startWall.add(prefill);
      endDate = _dateOf(prefilled);
      endTime = DraftClock(prefilled.hour, prefilled.minute);
    }
    startWall = _wall(startDate, startTime);
    final endWall = _wall(endDate, endTime);
    final startAt = startWall == null ? null : fromAlmatyWall(startWall);
    final endAt = endWall == null ? null : fromAlmatyWall(endWall);
    return EventSchedule(
      startDate: startDate,
      startTime: startTime,
      endDate: endDate,
      endTime: endTime,
      startAt: startAt,
      endAt: endAt,
      startIsToday: startDate != null && startDate == today,
      startPassed: startAt != null && !startAt.isAfter(now),
      endNotAfterStart:
          startAt != null && endAt != null && !endAt.isAfter(startAt),
      startsWithinHour:
          startAt != null &&
          startAt.isAfter(now) &&
          startAt.difference(now) < EventDraftRules.soon,
    );
  }

  static bool _isEnd(EventScheduleChange change) => switch (change) {
    ScheduleLoaded() => false,
    ScheduleDateTyped(:final end) => end,
    ScheduleDatePicked(:final end) => end,
    ScheduleTimeSet(:final end) => end,
  };

  static DateTime _dateOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime? _wall(DateTime? date, DraftClock? time) =>
      date == null || time == null
      ? null
      : DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
