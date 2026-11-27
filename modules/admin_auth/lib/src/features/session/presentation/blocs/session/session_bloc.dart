import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'session_event.dart';
part 'session_state.dart';
part 'session_bloc.freezed.dart';

const _requestTimeout = Duration(seconds: 10);

/// Interim admin session state (replaced by `staff_session` in 201.4).
/// Created without an initial event: the shell sends
/// [SessionEvent.checkRequested] once the app content is built.
@injectable
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(this._getCurrentSessionUseCase, this._signOutUseCase)
    : super(const SessionState()) {
    on<SessionEvent>(_onEvent, transformer: restartable());
  }

  final GetCurrentSessionUseCase _getCurrentSessionUseCase;
  final SignOutUseCase _signOutUseCase;
  ApiCancelToken? _cancelToken;

  Future<void> _onEvent(SessionEvent event, Emitter<SessionState> emit) async {
    switch (event) {
      case SessionCheckRequestedEvent():
        await _check(emit);
        return;
      case SessionSignOutRequestedEvent():
        await _signOut(emit);
        return;
      case SessionAccessDeniedAcknowledgedEvent():
        emit(state.copyWith(accessDenied: false));
        return;
    }
  }

  Future<void> _check(Emitter<SessionState> emit) async {
    _cancelToken?.cancel();
    final cancelToken = _cancelToken = ApiCancelToken();
    emit(state.copyWith(status: const StateStatus.loading()));

    final result = await _getCurrentSessionUseCase((
      cancelToken: cancelToken,
      timeout: _requestTimeout,
    ));
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (session) => emit(
        state.copyWith(
          user: session.user,
          accessDenied: session.accessDenied,
          status: const StateStatus.success(),
        ),
      ),
    );
  }

  Future<void> _signOut(Emitter<SessionState> emit) async {
    _cancelToken?.cancel();
    _cancelToken = null;
    // The repository clears the tokens even when the server call fails, so
    // either way the admin is signed out (the failure is tracked by the use
    // case; an error status here would show the session-failure page).
    await _signOutUseCase(const NoParams());
    if (emit.isDone) return;
    emit(const SessionState(status: StateStatus.success()));
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel();
    return super.close();
  }
}
