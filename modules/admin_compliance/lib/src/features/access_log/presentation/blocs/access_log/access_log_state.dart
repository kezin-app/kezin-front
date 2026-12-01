part of 'access_log_bloc.dart';

final class AccessLogState extends Equatable {
  const AccessLogState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.filter = AccessLogFilter.none,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<AccessLogEntry> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;
  final AccessLogFilter filter;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  AccessLogState copyWith({
    StateStatus? status,
    List<AccessLogEntry>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    AccessLogFilter? filter,
  }) => AccessLogState(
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
