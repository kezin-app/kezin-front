import 'package:equatable/equatable.dart';

/// What the Organizer is told before an edit is saved (BRQ-04 S2).
class EventSaveCheck extends Equatable {
  const EventSaveCheck({
    required this.notifiesParticipants,
    required this.withinTwoHours,
    required this.joinedCount,
  });

  /// The date, time, Event Location or Meeting Point changed: participants
  /// are notified and confirmations reset (R8, AC5).
  final bool notifiesParticipants;

  /// Less than 2 hours to the start of an event people joined: the edit may
  /// count as a cancellation (A8).
  final bool withinTwoHours;
  final int joinedCount;

  /// The save needs no confirmation.
  bool get isClear => !notifiesParticipants && !withinTwoHours;

  @override
  List<Object?> get props => [
    notifiesParticipants,
    withinTwoHours,
    joinedCount,
  ];
}
