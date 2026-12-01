part of 'feed_filters_bloc.dart';

@freezed
sealed class FeedFiltersEvent with _$FeedFiltersEvent {
  /// The feed opened: read the stored filters.
  const factory FeedFiltersEvent.started() = _Started;

  /// New filters were chosen, a chip was removed or Reset was tapped.
  const factory FeedFiltersEvent.applied(FeedFilters filters) = _Applied;
}
