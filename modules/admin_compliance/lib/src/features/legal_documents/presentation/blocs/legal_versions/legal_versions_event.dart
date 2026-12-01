part of 'legal_versions_bloc.dart';

sealed class LegalVersionsEvent extends Equatable {
  const LegalVersionsEvent();

  @override
  List<Object?> get props => const [];
}

final class LegalVersionsStartedEvent extends LegalVersionsEvent {
  const LegalVersionsStartedEvent();
}

/// Read the current page again.
final class LegalVersionsRefreshedEvent extends LegalVersionsEvent {
  const LegalVersionsRefreshedEvent();
}

final class LegalVersionsPageChangedEvent extends LegalVersionsEvent {
  const LegalVersionsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

final class LegalVersionsFilterChangedEvent extends LegalVersionsEvent {
  const LegalVersionsFilterChangedEvent(this.filter);

  final LegalVersionFilter filter;

  @override
  List<Object?> get props => [filter];
}
