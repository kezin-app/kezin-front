part of 'case_search_bloc.dart';

final class CaseSearchState extends Equatable {
  const CaseSearchState({
    this.status = const StateStatus.initial(),
    this.caseId,
  });

  final StateStatus status;

  /// The case the last successful search found; null when none has the
  /// number.
  final String? caseId;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, caseId];
}
