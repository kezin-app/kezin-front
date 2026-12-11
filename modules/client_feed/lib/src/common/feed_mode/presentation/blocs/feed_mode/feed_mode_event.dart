part of 'feed_mode_bloc.dart';

@freezed
sealed class FeedModeEvent with _$FeedModeEvent {
  /// The feed opened or was pulled to refresh: read the stored mode.
  const factory FeedModeEvent.started() = _Started;

  /// The switch was turned; [nonPersonalized] is the new position.
  const factory FeedModeEvent.toggled({required bool nonPersonalized}) =
      _Toggled;
}
