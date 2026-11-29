part of 'invitation_file_decision_bloc.dart';

final class InvitationFileDecisionState extends Equatable {
  const InvitationFileDecisionState({
    this.status = const StateStatus.initial(),
    this.decided,
  });

  final StateStatus status;

  /// The file as the server returned it after the last decision.
  final InvitationFile? decided;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, decided];
}
