part of 'feed_bloc.dart';

@freezed
sealed class FeedState with _$FeedState {
  const factory FeedState({
    @Default(StateStatus.initial()) StateStatus status,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows the loading state.
    @Default(false) bool isRetrying,
    @Default(<FeedCard>[]) List<FeedCard> events,

    /// The last loaded page, 1-based.
    @Default(1) int page,
    @Default(false) bool hasNext,

    /// The first page comes from the device (offline, BRQ-03 A3).
    @Default(false) bool fromCache,
    @Default(false) bool isRefreshing,
    @Default(false) bool isLoadingMore,

    /// Why a pull to refresh failed while the list stayed.
    Failure? refreshFailure,

    /// Why the next page failed; Retry asks for it again.
    Failure? loadMoreFailure,
  }) = _FeedState;
}
