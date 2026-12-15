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

  /// What "near you" is based on changed (BRQ-03 S6): the feed loads again
  /// with it.
  const factory FeedEvent.nearYouChanged(NearYouSelection near) =
      FeedNearYouChanged;

  /// The interface language changed (BRQ-14 AC2): the texts of the cards load
  /// again in it.
  const factory FeedEvent.languageChanged() = FeedLanguageChanged;

  /// The person signed in or out: the feed on screen was built for another
  /// viewer and loads again.
  const factory FeedEvent.viewerChanged() = FeedViewerChanged;
}
