import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/get_session_end_reason_use_case.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

@injectable
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc(
    this._signInUseCase,
    this._getSessionEndReasonUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const SignInState()) {
    on<SignInStartedEvent>(_onStarted);
    on<SignInEmailChangedEvent>(_onEmailChanged);
    on<SignInPasswordChangedEvent>(_onPasswordChanged);
    on<SignInSubmittedEvent>(_onSubmitted);
    on<SignInLockExpiredEvent>(_onLockExpired);
  }

  final SignInUseCase _signInUseCase;
  final GetSessionEndReasonUseCase _getSessionEndReasonUseCase;
  final DateTime Function() _now;

  Future<void> _onStarted(
    SignInStartedEvent event,
    Emitter<SignInState> emit,
  ) async {
    final result = await _getSessionEndReasonUseCase(const NoParams());
    final reason = result.getOrElse(() => null);
    if (reason != null) emit(state.copyWith(sessionEndReason: reason));
  }

  void _onEmailChanged(
    SignInEmailChangedEvent event,
    Emitter<SignInState> emit,
  ) => emit(state.copyWith(email: event.email));

  void _onPasswordChanged(
    SignInPasswordChangedEvent event,
    Emitter<SignInState> emit,
  ) => emit(state.copyWith(password: event.password));

  Future<void> _onSubmitted(
    SignInSubmittedEvent event,
    Emitter<SignInState> emit,
  ) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: const StateStatus.loading(), failure: null));

    final result = await _signInUseCase(
      SignInParams(email: state.email, password: state.password),
    );
    result.fold((failure) {
      final blockedUntil = switch (failure) {
        StaffAccountLockedFailure(:final blockedUntil?)
            when blockedUntil.isAfter(_now()) =>
          blockedUntil,
        _ => null,
      };
      emit(
        state.copyWith(
          status: StateStatus.error(failure),
          failure: failure,
          lockedUntil: blockedUntil,
        ),
      );
    }, (_) => emit(state.copyWith(status: const StateStatus.success())));
  }

  void _onLockExpired(SignInLockExpiredEvent event, Emitter<SignInState> emit) {
    if (!state.isLocked) return;
    emit(
      state.copyWith(
        status: const StateStatus.initial(),
        failure: null,
        lockedUntil: null,
      ),
    );
  }
}
