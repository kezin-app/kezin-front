part of 'case_list_bloc.dart';

final class CaseListState extends Equatable {
  const CaseListState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.loadedAt,
  });

  final StateStatus status;

  /// The loaded page in the server's order; it stays while a reload runs or
  /// fails.
  final List<CaseListItem> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// When [items] arrived: the clock the relative deadline texts count from.
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  CaseListState copyWith({
    StateStatus? status,
    List<CaseListItem>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    DateTime? loadedAt,
  }) => CaseListState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    loadedAt,
  ];
}
