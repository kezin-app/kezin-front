part of 'user_search_bloc.dart';

final class UserSearchState extends Equatable {
  const UserSearchState({
    this.status = const StateStatus.initial(),
    this.users = const [],
    this.query = UserSearchQuery.none,
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.refreshing = false,
  });

  final StateStatus status;

  /// The loaded page in the server's order. They stay on screen while a
  /// reload runs or fails.
  final List<AdminUserSummary> users;
  final UserSearchQuery query;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// The running reload was asked for by the Refresh button.
  final bool refreshing;

  /// The failure of the last load, if it failed.
  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  UserSearchState copyWith({
    StateStatus? status,
    List<AdminUserSummary>? users,
    UserSearchQuery? query,
    int? page,
    int? totalPages,
    int? totalItems,
    bool? refreshing,
  }) => UserSearchState(
    status: status ?? this.status,
    users: users ?? this.users,
    query: query ?? this.query,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    refreshing: refreshing ?? false,
  );

  @override
  List<Object?> get props => [
    status,
    users,
    query,
    page,
    totalPages,
    totalItems,
    refreshing,
  ];
}
