part of 'search_bloc.dart';

@freezed
sealed class SearchState with _$SearchState {
  const factory SearchState({
    /// The text in the field, as typed.
    @Default('') String query,
    @Default(StateStatus.initial()) StateStatus status,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows the loading state.
    @Default(false) bool isRetrying,
    @Default(<FeedCard>[]) List<FeedCard> events,

    /// The last loaded page, 1-based.
    @Default(1) int page,
    @Default(false) bool hasNext,
    @Default(false) bool isLoadingMore,

    /// Why the next page failed; Retry asks for it again.
    Failure? loadMoreFailure,

    /// The recent queries of the device, newest first.
    @Default(<String>[]) List<String> recents,
  }) = _SearchState;

  const SearchState._();

  /// The text is long enough to be searched.
  bool get isSearching => query.trim().length >= SearchEventsUseCase.minLength;
}
