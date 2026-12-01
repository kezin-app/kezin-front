part of 'calendar_bloc.dart';

final class CalendarState extends Equatable {
  const CalendarState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.canWrite = false,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<CalendarDay> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// Whether the role changes what is listed (super admin and admin).
  final bool canWrite;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  CalendarState copyWith({
    StateStatus? status,
    List<CalendarDay>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    bool? canWrite,
  }) => CalendarState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    canWrite: canWrite ?? this.canWrite,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    canWrite,
  ];
}
