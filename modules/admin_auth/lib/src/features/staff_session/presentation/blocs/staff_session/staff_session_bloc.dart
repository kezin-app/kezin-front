import 'dart:async';

import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/restore_staff_session_use_case.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/sign_out_staff_use_case.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/watch_staff_session_end_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'staff_session_event.dart';
part 'staff_session_state.dart';

/// The staff session of the admin shell (BRQ-13 A16, R11; D-8). Created
/// without an initial event: the shell sends
/// [StaffSessionEvent.checkRequested] once the app content is built.
@injectable
class StaffSessionBloc extends Bloc<StaffSessionEvent, StaffSessionState> {
  StaffSessionBloc(
    this._restoreStaffSession,
    this._signOutStaff,
    this._watchStaffSessionEnd,
  ) : super(const StaffSessionState()) {
    on<StaffSessionCheckRequestedEvent>(_onCheckRequested);
    on<StaffSessionSignOutRequestedEvent>(_onSignOutRequested);
    on<_StaffSessionEndedEvent>(_onEnded);
    _endSubscription = _watchStaffSessionEnd
        .connect(const NoParams())
        .listen(
          (result) => result.fold(
            (_) {},
            (reason) => add(_StaffSessionEndedEvent(reason)),
          ),
        );
  }

  final RestoreStaffSessionUseCase _restoreStaffSession;
  final SignOutStaffUseCase _signOutStaff;
  final WatchStaffSessionEndUseCase _watchStaffSessionEnd;
  late final StreamSubscription<Either<Failure, StaffSessionEndReason>>
  _endSubscription;

  Future<void> _onCheckRequested(
    StaffSessionCheckRequestedEvent event,
    Emitter<StaffSessionState> emit,
  ) async {
    emit(_withStatus(const StateStatus.loading()));
    final result = await _restoreStaffSession(const NoParams());
    result.fold(
      (failure) => emit(
        failure is StaffSessionEndedFailure
            ? _ended(failure.reason)
            : _withStatus(StateStatus.error(failure)),
      ),
      (staff) => emit(
        StaffSessionState(staff: staff, status: const StateStatus.success()),
      ),
    );
  }

  Future<void> _onSignOutRequested(
    StaffSessionSignOutRequestedEvent event,
    Emitter<StaffSessionState> emit,
  ) async {
    await _signOutStaff(const NoParams());
    emit(const StaffSessionState(status: StateStatus.success()));
  }

  void _onEnded(
    _StaffSessionEndedEvent event,
    Emitter<StaffSessionState> emit,
  ) => emit(_ended(event.reason));

  StaffSessionState _ended(StaffSessionEndReason reason) => StaffSessionState(
    status: const StateStatus.success(),
    endReason: reason,
    shellOwnerId: state.shellUserId,
  );

  StaffSessionState _withStatus(StateStatus status) => StaffSessionState(
    staff: state.staff,
    status: status,
    endReason: state.endReason,
    shellOwnerId: state.shellOwnerId,
  );

  @override
  Future<void> close() async {
    await _endSubscription.cancel();
    await _watchStaffSessionEnd.disconnect();
    return super.close();
  }
}
