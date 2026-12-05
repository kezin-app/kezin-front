part of 'event_qr_bloc.dart';

@freezed
sealed class EventQrState with _$EventQrState {
  const factory EventQrState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    EventQrView? view,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows its loading state.
    @Default(false) bool retrying,
  }) = _EventQrState;
}
