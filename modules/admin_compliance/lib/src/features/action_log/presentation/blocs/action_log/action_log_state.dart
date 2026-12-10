part of 'action_log_bloc.dart';

final class ActionLogState extends Equatable {
  const ActionLogState({
    this.status = const StateStatus.initial(),
    this.refreshing = false,
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.filter = ActionLogFilter.none,
  });

  final StateStatus status;

  /// Whether the running reload was asked for by the Refresh button, which
  /// then shows the progress, not the table.
  final bool refreshing;

  /// The loaded page; it stays while a reload runs or fails.
  final List<ActionLogEntry> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;
  final ActionLogFilter filter;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  ActionLogState copyWith({
    StateStatus? status,
    bool? refreshing,
    List<ActionLogEntry>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    ActionLogFilter? filter,
  }) => ActionLogState(
    status: status ?? this.status,
    refreshing: refreshing ?? this.refreshing,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    filter: filter ?? this.filter,
  );

  @override
  List<Object?> get props => [
    status,
    refreshing,
    items,
    page,
    totalPages,
    totalItems,
    filter,
  ];
}
