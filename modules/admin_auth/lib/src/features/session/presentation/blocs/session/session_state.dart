part of 'session_bloc.dart';

@freezed
sealed class SessionState with _$SessionState {
  const factory SessionState({
    User? user,
    @Default(false) bool accessDenied,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _SessionState;
}
