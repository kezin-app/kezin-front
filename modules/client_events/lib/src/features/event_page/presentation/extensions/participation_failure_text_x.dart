import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The snackbar text of a failed participation action.
extension ParticipationFailureTextX on Failure {
  String participationMessage(BuildContext context) {
    final l10n = context.l10n;
    final failure = this;
    if (failure is ParticipationFailure) {
      return switch (failure.reason) {
        ParticipationFailureReason.eventFull => l10n.eventActionErrorFull,
        ParticipationFailureReason.restrictionNotMet =>
          l10n.eventActionErrorRestriction,
        ParticipationFailureReason.notJoinable ||
        ParticipationFailureReason.waitlistNotApplicable =>
          l10n.eventActionErrorNotJoinable,
        ParticipationFailureReason.confirmationWindow =>
          l10n.eventActionErrorConfirmationWindow,
        ParticipationFailureReason.organizerCannotJoin =>
          l10n.eventActionErrorOrganizer,
        ParticipationFailureReason.joinRightRequired =>
          l10n.eventActionErrorJoinRight,
        ParticipationFailureReason.gateRequired => l10n.eventActionErrorGate,
        ParticipationFailureReason.stateChanged =>
          l10n.eventActionErrorStateChanged,
        ParticipationFailureReason.eventUnavailable ||
        ParticipationFailureReason.genderNotDeclared =>
          l10n.eventActionErrorUnavailable,
      };
    }
    return switch (failure) {
      NoConnectionFailure() || TimeoutFailure() => l10n.eventActionErrorOffline,
      _ => l10n.eventActionErrorGeneric,
    };
  }

  /// A failure that never reached the server can be retried (BRQ-05 A12).
  bool get isRetryable => switch (this) {
    NoConnectionFailure() || TimeoutFailure() => true,
    _ => false,
  };
}
