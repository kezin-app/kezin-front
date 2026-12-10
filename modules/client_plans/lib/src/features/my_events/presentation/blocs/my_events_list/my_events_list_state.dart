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

    /// A refresh failed while the list was on screen: the list stays and the
    /// view reports it with a snackbar (once per [refreshFailureSerial]).
    Failure? refreshFailure,
    @Default(0) int refreshFailureSerial,
  }) = _MyEventsListState;
}
