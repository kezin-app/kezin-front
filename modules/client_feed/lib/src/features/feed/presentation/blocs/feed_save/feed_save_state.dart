part of 'feed_save_bloc.dart';

@freezed
sealed class FeedSaveState with _$FeedSaveState {
  const factory FeedSaveState({
    /// The saved state of the cards toggled here, by event id; it wins over
    /// the state the card was loaded with.
    @Default(<String, bool>{}) Map<String, bool> saved,

    /// The events whose save runs; another tap on them is dropped.
    @Default(<String>{}) Set<String> busy,

    /// Whether the failed change was a save (true) or a removal (false).
    @Default(true) bool failedToSave,

    /// Counts failures: each shows one Snackbar.
    @Default(0) int failureSerial,
  }) = _FeedSaveState;
}
