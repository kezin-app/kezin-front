part of 'staff_alerts_bloc.dart';

final class StaffAlertsState extends Equatable {
  const StaffAlertsState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.unreadCount = 0,
    this.unreadOnly = false,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<StaffAlert> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// The unread alerts of the signed-in staff member, as the server counts.
  final int unreadCount;
  final bool unreadOnly;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  StaffAlertsState copyWith({
    StateStatus? status,
    List<StaffAlert>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    int? unreadCount,
    bool? unreadOnly,
  }) => StaffAlertsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    unreadCount: unreadCount ?? this.unreadCount,
    unreadOnly: unreadOnly ?? this.unreadOnly,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    unreadCount,
    unreadOnly,
  ];
}
