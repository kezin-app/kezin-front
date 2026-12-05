part of 'event_page_bloc.dart';

@freezed
sealed class EventPageState with _$EventPageState {
  const factory EventPageState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    EventPageDetail? event,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows its loading state.
    @Default(false) bool retrying,
  }) = _EventPageState;
}
