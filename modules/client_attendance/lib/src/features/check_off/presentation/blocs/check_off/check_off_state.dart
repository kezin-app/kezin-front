part of 'check_off_bloc.dart';

@freezed
sealed class CheckOffState with _$CheckOffState {
  const factory CheckOffState({
    @Default(StateStatus.initial()) StateStatus status,

    /// Set only with a successful load.
    RosterView? view,

    /// The people ticked now, before «Готово».
    @Default(<String>{}) Set<String> ticked,

    /// The state of «Готово».
    @Default(StateStatus.initial()) StateStatus saveStatus,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows its loading state.
    @Default(false) bool retrying,
  }) = _CheckOffState;
}
