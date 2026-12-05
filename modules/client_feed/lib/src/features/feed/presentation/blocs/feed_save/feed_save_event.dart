part of 'feed_save_bloc.dart';

@freezed
sealed class FeedSaveEvent with _$FeedSaveEvent {
  /// The Save toggle of the card of [eventId] asked for [saved].
  const factory FeedSaveEvent.toggled(String eventId, {required bool saved}) =
      FeedSaveToggled;
}
