part of 'user_search_bloc.dart';

sealed class UserSearchEvent extends Equatable {
  const UserSearchEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: list everyone, newest first.
final class UserSearchStartedEvent extends UserSearchEvent {
  const UserSearchStartedEvent();
}

/// Reload the current page (the retry and refresh buttons). [fromButton] is
/// true for the Refresh button: it then shows the progress, not the table.
final class UserSearchRefreshedEvent extends UserSearchEvent {
  const UserSearchRefreshedEvent({this.fromButton = false});

  final bool fromButton;

  @override
  List<Object?> get props => [fromButton];
}

/// Search for [text]; empty resets the search. Goes back to page one.
final class UserSearchSubmittedEvent extends UserSearchEvent {
  const UserSearchSubmittedEvent(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// What the text is matched against changed. It reloads only while there is
/// a search text.
final class UserSearchByChangedEvent extends UserSearchEvent {
  const UserSearchByChangedEvent(this.searchBy);

  final UserSearchBy searchBy;

  @override
  List<Object?> get props => [searchBy];
}

/// Apply the status filter; goes back to page one.
final class UserSearchStatusChangedEvent extends UserSearchEvent {
  const UserSearchStatusChangedEvent(this.status);

  final UserStatusFilter status;

  @override
  List<Object?> get props => [status];
}

/// Go to a page (1-based).
final class UserSearchPageChangedEvent extends UserSearchEvent {
  const UserSearchPageChangedEvent(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}
