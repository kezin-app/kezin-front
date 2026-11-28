part of 'automated_decisions_bloc.dart';

final class AutomatedDecisionsState extends Equatable {
  const AutomatedDecisionsState({
    this.status = const StateStatus.initial(),
    this.userId,
    this.decisions = const [],
  });

  final StateStatus status;
  final String? userId;

  /// The decisions on screen; they stay while a reload runs or fails.
  final List<AutomatedDecision> decisions;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, userId, decisions];
}
