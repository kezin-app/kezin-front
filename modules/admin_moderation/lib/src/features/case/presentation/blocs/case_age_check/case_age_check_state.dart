part of 'case_age_check_bloc.dart';

final class CaseAgeCheckState extends Equatable {
  const CaseAgeCheckState({
    this.status = const StateStatus.initial(),
    this.applied,
  });

  final StateStatus status;

  /// What the last successful decision left behind.
  final AppliedAction? applied;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, applied];
}
