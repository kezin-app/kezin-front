part of 'case_bloc.dart';

sealed class CaseEvent extends Equatable {
  const CaseEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened [caseId]: load it.
final class CaseStartedEvent extends CaseEvent {
  const CaseStartedEvent(this.caseId);

  final String caseId;

  @override
  List<Object?> get props => [caseId];
}

/// Reload the case (the retry and refresh buttons).
final class CaseRefreshedEvent extends CaseEvent {
  const CaseRefreshedEvent();
}

/// The server changed the case (an assignment): show [detail].
final class CaseReplacedEvent extends CaseEvent {
  const CaseReplacedEvent(this.detail);

  final CaseDetail detail;

  @override
  List<Object?> get props => [detail];
}
