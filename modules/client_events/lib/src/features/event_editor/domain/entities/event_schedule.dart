import 'package:equatable/equatable.dart';

/// A time of day on the Almaty wall clock.
class DraftClock extends Equatable {
  const DraftClock(this.hour, this.minute);

  final int hour;
  final int minute;

  @override
  List<Object?> get props => [hour, minute];
}

/// The start and end of an event as the «Когда» sheet holds them while they
/// are typed (BRQ-04 R2, R18, R19): Almaty wall-clock dates (date only) and
/// times, any of them still missing, and what the rules say about them.
class EventSchedule extends Equatable {
  const EventSchedule({
    this.startDate,
    this.startTime,
    this.endDate,
    this.endTime,
    this.startAt,
    this.endAt,
    this.startIsToday = false,
    this.startPassed = false,
    this.endNotAfterStart = false,
    this.startsWithinHour = false,
  });

  final DateTime? startDate;
  final DraftClock? startTime;
  final DateTime? endDate;
  final DraftClock? endTime;

  /// The UTC instants, once the date and the time of a side are both set.
  final DateTime? startAt;
  final DateTime? endAt;

  /// The start date is today in Almaty («Сегодня, …»).
  final bool startIsToday;

  /// The start is not in the future: «Это время уже прошло» (R2).
  final bool startPassed;

  /// The end is not after the start: «Конец должен быть позже начала» (AC2).
  final bool endNotAfterStart;

  /// The start is less than an hour away (A3).
  final bool startsWithinHour;

  /// The end is on the day of the start («Тот же день»).
  bool get endSameDay {
    final start = startDate;
    final end = endDate;
    return start != null && end != null && start == end;
  }

  @override
  List<Object?> get props => [
    startDate,
    startTime,
    endDate,
    endTime,
    startAt,
    endAt,
    startIsToday,
    startPassed,
    endNotAfterStart,
    startsWithinHour,
  ];
}

/// One change made in the «Когда» sheet.
sealed class EventScheduleChange extends Equatable {
  const EventScheduleChange();
}

/// The sheet opened on the Draft's instants.
final class ScheduleLoaded extends EventScheduleChange {
  const ScheduleLoaded({this.startAt, this.endAt});

  final DateTime? startAt;
  final DateTime? endAt;

  @override
  List<Object?> get props => [startAt, endAt];
}

/// A date typed as ДД.ММ, without a year (R18); null day and month clear it.
final class ScheduleDateTyped extends EventScheduleChange {
  const ScheduleDateTyped({required this.end, this.day, this.month});

  /// The end date; false is the start date.
  final bool end;
  final int? day;
  final int? month;

  @override
  List<Object?> get props => [end, day, month];
}

/// A full date chosen in the calendar.
final class ScheduleDatePicked extends EventScheduleChange {
  const ScheduleDatePicked({required this.end, required this.date});

  final bool end;
  final DateTime date;

  @override
  List<Object?> get props => [end, date];
}

/// A time typed or chosen; null clears it.
final class ScheduleTimeSet extends EventScheduleChange {
  const ScheduleTimeSet({required this.end, this.time});

  final bool end;
  final DraftClock? time;

  @override
  List<Object?> get props => [end, time];
}
