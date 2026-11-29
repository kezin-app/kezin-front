part of 'invitation_file_decision_bloc.dart';

sealed class InvitationFileDecisionEvent extends Equatable {
  const InvitationFileDecisionEvent();

  @override
  List<Object?> get props => const [];
}

/// Decide the file in [params].
final class InvitationFileDecisionSubmittedEvent
    extends InvitationFileDecisionEvent {
  const InvitationFileDecisionSubmittedEvent(this.params);

  final ResolveInvitationFileParams params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result, when the decision dialog opens again.
final class InvitationFileDecisionResetEvent
    extends InvitationFileDecisionEvent {
  const InvitationFileDecisionResetEvent();
}
