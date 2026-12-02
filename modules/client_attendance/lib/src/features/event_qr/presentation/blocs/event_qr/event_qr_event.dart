part of 'event_qr_bloc.dart';

@freezed
sealed class EventQrEvent with _$EventQrEvent {
  /// The screen opened.
  const factory EventQrEvent.started() = EventQrStarted;

  /// Retry after a failure.
  const factory EventQrEvent.retried() = EventQrRetried;

  /// Read the code and the counter again while the screen stays open.
  const factory EventQrEvent.refreshed() = EventQrRefreshed;
}
