part of 'queue_bloc.dart';

final class QueueState extends Equatable {
  const QueueState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.filter = QueueFilter.none,
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.loadedAt,
    this.canRegister = false,
  });

  final StateStatus status;

  /// The loaded page in the server's order. They stay on screen while a
  /// reload runs or fails.
  final List<QueueItem> items;
  final QueueFilter filter;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// When [items] arrived: the clock the relative deadline texts count from.
  final DateTime? loadedAt;

  /// Whether the signed-in role may register a case by hand.
  final bool canRegister;

  /// The failure of the last load, if it failed.
  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  QueueState copyWith({
    StateStatus? status,
    List<QueueItem>? items,
    QueueFilter? filter,
    int? page,
    int? totalPages,
    int? totalItems,
    DateTime? loadedAt,
    bool? canRegister,
  }) => QueueState(
    status: status ?? this.status,
    items: items ?? this.items,
    filter: filter ?? this.filter,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    loadedAt: loadedAt ?? this.loadedAt,
    canRegister: canRegister ?? this.canRegister,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    filter,
    page,
    totalPages,
    totalItems,
    loadedAt,
    canRegister,
  ];
}
