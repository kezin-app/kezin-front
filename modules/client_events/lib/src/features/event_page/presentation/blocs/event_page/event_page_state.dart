part of 'event_page_bloc.dart';

@freezed
sealed class EventPageState with _$EventPageState {
  const factory EventPageState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    EventPageDetail? event,
  }) = _EventPageState;
}
