import 'package:core/core.dart';

/// Why the server refused a participation action (BRQ-05 error codes).
enum ParticipationFailureReason {
  /// `EVENT_NOT_FOUND`, or a blocked viewer: the answer never says which
  /// (BRQ-05 A4).
  eventUnavailable,

  /// `EVENT_FULL`: an Open event without a free seat; the waitlist is offered.
  eventFull,

  /// `EVENT_NOT_FULL` or `WAITLIST_REQUIRES_REQUEST`: the waitlist is not the
  /// right action now.
  waitlistNotApplicable,

  /// `GENDER_NOT_DECLARED`: ask once, privately, and retry (Q-GENDER).
  genderNotDeclared,

  /// `EVENT_RESTRICTION_NOT_MET`: the age or gender restriction (A2).
  restrictionNotMet,

  /// `EVENT_NOT_JOINABLE` or `EVENT_ALREADY_STARTED`.
  notJoinable,

  /// `ORGANIZER_CANNOT_JOIN`.
  organizerCannotJoin,

  /// `PRIVATE_EVENT_JOIN_RIGHT_REQUIRED` or `PRIVATE_LINK_INVALID`.
  joinRightRequired,

  /// `PHONE_VERIFICATION_REQUIRED` or `RISK_ACKNOWLEDGMENT_REQUIRED`: the
  /// server's second guard behind the client gate.
  gateRequired,

  /// `ALREADY_PARTICIPATING`, `ALREADY_WAITLISTED`, `NOT_PARTICIPATING`,
  /// `NOT_WAITLISTED`, `JOIN_REQUEST_NOT_FOUND`, `JOIN_REQUEST_NOT_PENDING`:
  /// the state moved on; the page reloads.
  stateChanged,

  /// `CONFIRMATION_WINDOW_NOT_OPEN` or `CONFIRMATION_WINDOW_CLOSED`.
  confirmationWindow,
}

/// A refusal of a participation action, typed by `details.error_code`
/// (never by message text).
final class ParticipationFailure extends Failure {
  const ParticipationFailure({
    required this.reason,
    required super.source,
    super.details,
  });

  final ParticipationFailureReason reason;

  @override
  List<Object?> get props => [...super.props, reason];
}
