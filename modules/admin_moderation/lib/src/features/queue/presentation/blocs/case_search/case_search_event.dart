part of 'case_search_bloc.dart';

sealed class CaseSearchEvent extends Equatable {
  const CaseSearchEvent();

  @override
  List<Object?> get props => const [];
}

/// Find the case with [caseNumber].
final class CaseSearchSubmittedEvent extends CaseSearchEvent {
  const CaseSearchSubmittedEvent(this.caseNumber);

  final String caseNumber;

  @override
  List<Object?> get props => [caseNumber];
}
