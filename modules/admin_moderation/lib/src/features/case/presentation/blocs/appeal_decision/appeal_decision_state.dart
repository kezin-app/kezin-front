part of 'appeal_decision_bloc.dart';

final class AppealDecisionState extends Equatable {
  const AppealDecisionState({
    this.status = const StateStatus.initial(),
    this.decided,
  });

  final StateStatus status;

  /// The case as the server returned it after the last decision.
  final CaseDetail? decided;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, decided];
}
