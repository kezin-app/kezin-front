part of 'user_tab_bloc.dart';

sealed class UserTabEvent extends Equatable {
  const UserTabEvent();

  @override
  List<Object?> get props => const [];
}

/// The tab of [userId] opened on [tab].
final class UserTabStartedEvent extends UserTabEvent {
  const UserTabStartedEvent({required this.userId, required this.tab});

  final String userId;
  final UserProfileTab tab;

  @override
  List<Object?> get props => [userId, tab];
}

/// The direction of a tab changed (by or against).
final class UserTabChangedEvent extends UserTabEvent {
  const UserTabChangedEvent(this.tab);

  final UserProfileTab tab;

  @override
  List<Object?> get props => [tab];
}

final class UserTabPageChangedEvent extends UserTabEvent {
  const UserTabPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

final class UserTabRefreshedEvent extends UserTabEvent {
  const UserTabRefreshedEvent();
}
