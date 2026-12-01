part of 'incident_list_bloc.dart';

sealed class IncidentListEvent extends Equatable {
  const IncidentListEvent();

  @override
  List<Object?> get props => const [];
}

final class IncidentListStartedEvent extends IncidentListEvent {
  const IncidentListStartedEvent();
}

/// Read the current page again.
final class IncidentListRefreshedEvent extends IncidentListEvent {
  const IncidentListRefreshedEvent();
}

final class IncidentListPageChangedEvent extends IncidentListEvent {
  const IncidentListPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// Null lists every status.
final class IncidentListStatusChangedEvent extends IncidentListEvent {
  const IncidentListStatusChangedEvent(this.status);

  final IncidentStatus? status;

  @override
  List<Object?> get props => [status];
}

final class IncidentListSortChangedEvent extends IncidentListEvent {
  const IncidentListSortChangedEvent(this.sortKey);

  final IncidentSortKey sortKey;

  @override
  List<Object?> get props => [sortKey];
}
