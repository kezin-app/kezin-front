import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'session_event.dart';
part 'session_state.dart';
part 'session_bloc.freezed.dart';

/// Interim admin session state on the in-memory staff session (replaced by
/// `staff_session` in 201.4). Created without an initial event: the shell
/// sends [SessionEvent.checkRequested] once the app content is built.
@injectable
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(this._getCurrentSessionUseCase, this._signOutUseCase)
    : super(const SessionState()) {
    on<SessionCheckRequestedEvent>(_onCheckRequested);
    on<SessionSignOutRequestedEvent>(_onSignOutRequested);
  }

  final GetCurrentSessionUseCase _getCurrentSessionUseCase;
  final SignOutUseCase _signOutUseCase;

  Future<void> _onCheckRequested(
    SessionCheckRequestedEvent event,
    Emitter<SessionState> emit,
  ) async {
    final result = await _getCurrentSessionUseCase(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (staff) => emit(
        SessionState(staff: staff, status: const StateStatus.success()),
      ),
    );
  }

  Future<void> _onSignOutRequested(
    SessionSignOutRequestedEvent event,
    Emitter<SessionState> emit,
  ) async {
    await _signOutUseCase(const NoParams());
    emit(const SessionState(status: StateStatus.success()));
  }
}
