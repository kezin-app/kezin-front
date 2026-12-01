part of 'action_log_bloc.dart';

final class ActionLogState extends Equatable {
  const ActionLogState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.filter = ActionLogFilter.none,
  });

  final StateStatus status;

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
    List<ActionLogEntry>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    ActionLogFilter? filter,
  }) => ActionLogState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    filter: filter ?? this.filter,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    filter,
  ];
}
