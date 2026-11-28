part of 'case_list_bloc.dart';

sealed class CaseListEvent extends Equatable {
  const CaseListEvent();

  @override
  List<Object?> get props => const [];
}

/// The list opened: load its first page.
final class CaseListStartedEvent extends CaseListEvent {
  const CaseListStartedEvent(this.query, {this.excludeCaseId});

  final CaseListQuery query;

  /// The case the list is shown in, left out of the list.
  final String? excludeCaseId;

  @override
  List<Object?> get props => [query, excludeCaseId];
}

/// Reload the current page.
final class CaseListRefreshedEvent extends CaseListEvent {
  const CaseListRefreshedEvent();
}

/// Go to a page (1-based).
final class CaseListPageChangedEvent extends CaseListEvent {
  const CaseListPageChangedEvent(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}
