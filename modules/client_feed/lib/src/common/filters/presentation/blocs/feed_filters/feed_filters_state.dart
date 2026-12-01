part of 'feed_filters_bloc.dart';

@freezed
sealed class FeedFiltersState with _$FeedFiltersState {
  const factory FeedFiltersState({
    @Default(FeedFilters.empty) FeedFilters filters,

    /// Why the last apply failed; the previous filters stay.
    Failure? failure,

    /// Counts failures so each one is shown once.
    @Default(0) int failureSerial,

    /// Counts applied changes: the feed and the search reload on each.
    @Default(0) int appliedSerial,
  }) = _FeedFiltersState;
}
