import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:core/core.dart';

/// Maps the backend refusals of the participation actions to
/// [ParticipationFailure] by `details.error_code`. Any other code, and every
/// transport failure, stays as it is.
extension ParticipationFailureMapper on Failure {
  Failure toParticipationFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final reason = switch (details.errorCode) {
      'EVENT_NOT_FOUND' => ParticipationFailureReason.eventUnavailable,
      'EVENT_FULL' => ParticipationFailureReason.eventFull,
      'EVENT_NOT_FULL' || 'WAITLIST_REQUIRES_REQUEST' =>
        ParticipationFailureReason.waitlistNotApplicable,
      'GENDER_NOT_DECLARED' => ParticipationFailureReason.genderNotDeclared,
      'EVENT_RESTRICTION_NOT_MET' =>
        ParticipationFailureReason.restrictionNotMet,
      'EVENT_NOT_JOINABLE' ||
      'EVENT_ALREADY_STARTED' => ParticipationFailureReason.notJoinable,
      'ORGANIZER_CANNOT_JOIN' => ParticipationFailureReason.organizerCannotJoin,
      'PRIVATE_EVENT_JOIN_RIGHT_REQUIRED' ||
      'PRIVATE_LINK_INVALID' => ParticipationFailureReason.joinRightRequired,
      'PHONE_VERIFICATION_REQUIRED' ||
      'RISK_ACKNOWLEDGMENT_REQUIRED' => ParticipationFailureReason.gateRequired,
      'ALREADY_PARTICIPATING' ||
      'ALREADY_WAITLISTED' ||
      'NOT_PARTICIPATING' ||
      'NOT_WAITLISTED' ||
      'JOIN_REQUEST_NOT_FOUND' ||
      'JOIN_REQUEST_NOT_PENDING' => ParticipationFailureReason.stateChanged,
      'CONFIRMATION_WINDOW_NOT_OPEN' || 'CONFIRMATION_WINDOW_CLOSED' =>
        ParticipationFailureReason.confirmationWindow,
      _ => null,
    };
    if (reason == null) return failure;
    return ParticipationFailure(
      reason: reason,
      source: failure.source,
      details: details,
    );
  }
}
