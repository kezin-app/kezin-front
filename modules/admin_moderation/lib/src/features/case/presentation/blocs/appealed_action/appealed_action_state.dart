part of 'appealed_action_bloc.dart';

final class AppealedActionState extends Equatable {
  const AppealedActionState({
    this.status = const StateStatus.initial(),
    this.action,
  });

  final StateStatus status;
  final CaseAction? action;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, action];
}
