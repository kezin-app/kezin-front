import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:equatable/equatable.dart';

/// What the action area of an event page offers the viewer right now
/// (BRQ-05 S1-S5, BRQ-01 A1).
sealed class EventAction extends Equatable {
  const EventAction();

  @override
  List<Object?> get props => const [];
}

/// Nothing: the viewer is the organizer, the event started or ended, the
/// event is not joinable for them, or the state is not known yet.
final class EventActionNone extends EventAction {
  const EventActionNone();
}

/// "Join": instant for an Open event, a request for an Approval event or a
/// restricted viewer. A guest taps it too and meets the auth wall.
final class EventActionJoin extends EventAction {
  const EventActionJoin({required this.isGuest, this.restriction});

  final bool isGuest;

  /// Set when the viewer's reliability restriction turns the join into a
  /// request (BRQ-05 A3, R10): the reason is shown with "Appeal".
  final ReliabilityRestrictionNotice? restriction;

  @override
  List<Object?> get props => [isGuest, restriction];
}

/// "Join waitlist" of a full Open event (BRQ-05 S3).
final class EventActionJoinWaitlist extends EventAction {
  const EventActionJoinWaitlist({required this.isGuest});

  final bool isGuest;

  @override
  List<Object?> get props => [isGuest];
}

/// The viewer's age or gender does not meet the restriction (A2, AC3): shown
/// with the restriction, no join.
final class EventActionRestricted extends EventAction {
  const EventActionRestricted();
}

/// A pending join request: "Request sent" with "Cancel request" (S2). Under
/// the reliability restriction the reason is shown with "Appeal" (A3, R10).
final class EventActionRequested extends EventAction {
  const EventActionRequested({this.restriction});

  final ReliabilityRestrictionNotice? restriction;

  @override
  List<Object?> get props => [restriction];
}

/// On the waitlist: the position and "Leave waitlist" (S3).
final class EventActionWaitlisted extends EventAction {
  const EventActionWaitlisted({this.position});

  final int? position;

  @override
  List<Object?> get props => [position];
}

/// "You are going", with "I'm coming" inside the 24 h window (S4) and
/// "Leave" before the start (S5).
final class EventActionGoing extends EventAction {
  const EventActionGoing({
    required this.canConfirm,
    required this.isConfirmed,
    required this.needsReconfirm,
    required this.canLeave,
  });

  /// "I'm coming" can be tapped now.
  final bool canConfirm;

  /// The viewer's confirmation is current.
  final bool isConfirmed;

  /// The Organizer changed date, time or place and the confirmation was reset
  /// (A8).
  final bool needsReconfirm;
  final bool canLeave;

  @override
  List<Object?> get props => [
    canConfirm,
    isConfirmed,
    needsReconfirm,
    canLeave,
  ];
}

/// The QR code of an event for its Organizer (BRQ-06 R2).
enum QrAvailability {
  /// Before start - 1 h: "Show QR" is not offered and the window is explained.
  notYet,

  /// Inside [start - 1 h, end + 2 h]: "Show QR".
  offered,

  /// After end + 2 h: not offered, the window is explained.
  closed,
}

/// "Who was there" of an event for its Organizer (BRQ-06 R3, A7).
enum CheckOffAvailability {
  /// Before the start.
  notYet,

  /// From the start to end + 24 h.
  open,

  /// After end + 24 h: read-only.
  readOnly,
}

/// What the Organizer can do about attendance now (BRQ-06 S1, S2).
class OrganizerAttendance extends Equatable {
  const OrganizerAttendance({required this.qr, required this.checkOff});

  final QrAvailability qr;
  final CheckOffAvailability checkOff;

  @override
  List<Object?> get props => [qr, checkOff];
}

/// The viewer is the Organizer: attendance actions only; the participant
/// actions do not apply to them.
final class EventActionOrganizer extends EventAction {
  const EventActionOrganizer(this.attendance);

  final OrganizerAttendance attendance;

  @override
  List<Object?> get props => [attendance];
}
