part of 'my_events_list_bloc.dart';

@freezed
sealed class MyEventsListState with _$MyEventsListState {
  const factory MyEventsListState({
    @Default(true) bool loading,
    @Default(<PlanItem>[]) List<PlanItem> items,

    /// The network failed and the last list of the session is shown (A9).
    @Default(false) bool fromCache,

    /// The load failed and there is nothing to show.
    Failure? failure,
  }) = _MyEventsListState;
}
