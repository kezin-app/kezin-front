part of 'feed_mode_bloc.dart';

@freezed
sealed class FeedModeState with _$FeedModeState {
  const factory FeedModeState({
    @Default(FeedMode.personalized) FeedMode mode,
    @Default(false) bool saving,

    /// Why the last save failed; the switch went back.
    Failure? failure,

    /// Counts failures so each one is shown once.
    @Default(0) int failureSerial,

    /// Counts saved changes: the feed reloads on each.
    @Default(0) int appliedSerial,
  }) = _FeedModeState;
}
