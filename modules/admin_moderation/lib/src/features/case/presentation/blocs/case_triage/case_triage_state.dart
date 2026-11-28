part of 'case_triage_bloc.dart';

final class CaseTriageState extends Equatable {
  const CaseTriageState({
    this.status = const StateStatus.initial(),
    this.triaged,
  });

  final StateStatus status;

  /// The case as the server returned it after the last triage.
  final CaseDetail? triaged;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, triaged];
}
