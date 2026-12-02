part of 'event_share_bloc.dart';

@freezed
sealed class EventShareEvent with _$EventShareEvent {
  /// "Share" was tapped on the event page.
  const factory EventShareEvent.pressed({
    required String title,
    required bool isGuest,
    required String languageCode,
    String? categoryId,
    String? eventType,
  }) = EventSharePressed;
}
