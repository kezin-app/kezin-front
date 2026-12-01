part of 'user_tab_bloc.dart';

final class UserTabState extends Equatable {
  const UserTabState({
    this.status = const StateStatus.initial(),
    this.userId = '',
    this.tab,
    this.rows = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
  });

  final StateStatus status;
  final String userId;
  final UserProfileTab? tab;

  /// They stay on screen while a reload runs or fails.
  final List<UserTabRow> rows;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  UserTabState copyWith({
    StateStatus? status,
    String? userId,
    UserProfileTab? tab,
    List<UserTabRow>? rows,
    int? page,
    int? totalPages,
    int? totalItems,
  }) => UserTabState(
    status: status ?? this.status,
    userId: userId ?? this.userId,
    tab: tab ?? this.tab,
    rows: rows ?? this.rows,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
  );

  @override
  List<Object?> get props => [
    status,
    userId,
    tab,
    rows,
    page,
    totalPages,
    totalItems,
  ];
}
