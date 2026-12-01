part of 'feed_bloc.dart';

@freezed
sealed class FeedEvent with _$FeedEvent {
  /// The Feed tab opened.
  const factory FeedEvent.started() = FeedStarted;

  /// Retry after the first page failed.
  const factory FeedEvent.retried() = FeedRetried;

  /// Pull to refresh.
  const factory FeedEvent.refreshed() = FeedRefreshed;

  /// The list neared its end, or Retry after a next page failed.
  const factory FeedEvent.nextPageRequested() = FeedNextPageRequested;
}
