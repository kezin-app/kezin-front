import 'package:equatable/equatable.dart';

/// What the viewer's Join button does (contract `EventJoinAvailability`,
/// computed by the server so the card and the join cannot disagree).
enum JoinAvailability {
  join,
  request,
  joinWaitlist,
  restrictionNotMet,
  member,
  unavailable;

  static JoinAvailability fromKey(String? key) => switch (key) {
    'join' => join,
    'request' => request,
    'join_waitlist' => joinWaitlist,
    'restriction_not_met' => restrictionNotMet,
    'member' => member,
    _ => unavailable,
  };
}

/// The signed-in viewer's own state on an event page (BRQ-03 S1.4, BRQ-05
/// S1-S3). A guest has none.
class EventViewer extends Equatable {
  const EventViewer({
    required this.isSaved,
    required this.joinAvailability,
    this.participationStatus,
    this.waitlistPosition,
  });

  final bool isSaved;
  final JoinAvailability joinAvailability;

  /// The contract's `ParticipationStatus` (`going`, `pending`, ...), or null.
  final String? participationStatus;
  final int? waitlistPosition;

  @override
  List<Object?> get props => [
    isSaved,
    joinAvailability,
    participationStatus,
    waitlistPosition,
  ];
}
