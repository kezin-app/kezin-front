part of 'search_bloc.dart';

@freezed
sealed class SearchEvent with _$SearchEvent {
  /// The search screen opened: read the recent queries.
  const factory SearchEvent.started() = _Started;

  /// The text changed, or was [submitted] (the keyboard's search key, a
  /// recent query tapped or Retry): a submitted query is searched at once
  /// and kept in the recent queries.
  const factory SearchEvent.queryChanged({
    required String text,
    @Default(false) bool submitted,
  }) = _QueryChanged;

  /// The list neared its end, or Retry after the next page failed.
  const factory SearchEvent.nextPageRequested() = _NextPageRequested;

  /// The remove button of a recent query.
  const factory SearchEvent.recentRemoved(String query) = _RecentRemoved;

  /// "Clear history".
  const factory SearchEvent.recentsCleared() = _RecentsCleared;

  /// An event of the results was opened: keep [query] in the recent queries.
  const factory SearchEvent.resultOpened(String query) = _ResultOpened;
}
