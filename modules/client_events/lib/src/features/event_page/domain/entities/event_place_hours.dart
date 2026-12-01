import 'package:equatable/equatable.dart';

/// Opening hours of a catalog place on the event date, not today (BRQ-04
/// S7 step 6, AC18, R14). Informational.
class EventPlaceHours extends Equatable {
  const EventPlaceHours({
    required this.isClosed,
    required this.intervals,
    this.date,
    this.accessNote,
    this.checkedAt,
  });

  final DateTime? date;
  final bool isClosed;

  /// `HH:mm` pairs, in the order given.
  final List<EventHoursInterval> intervals;
  final String? accessNote;

  /// The date of the last check ("as of").
  final DateTime? checkedAt;

  @override
  List<Object?> get props => [date, isClosed, intervals, accessNote, checkedAt];
}

/// One opening interval; `24:00` is shown as `00:00` by the screen.
class EventHoursInterval extends Equatable {
  const EventHoursInterval({required this.opens, required this.closes});

  final String opens;
  final String closes;

  @override
  List<Object?> get props => [opens, closes];
}
