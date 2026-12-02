part of 'event_qr_bloc.dart';

@freezed
sealed class EventQrState with _$EventQrState {
  const factory EventQrState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    EventQrView? view,
  }) = _EventQrState;
}
