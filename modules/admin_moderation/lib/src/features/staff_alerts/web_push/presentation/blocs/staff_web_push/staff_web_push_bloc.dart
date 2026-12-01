import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/disable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/dismiss_staff_web_push_prompt_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/enable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/set_up_staff_web_push_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'staff_web_push_event.dart';
part 'staff_web_push_state.dart';

/// Browser notifications of the signed-in staff member (BRQ-13 A2). A single
/// instance serves the shell (explanation, registration, sign-out cleanup)
/// and the alerts screen (the "notifications off" notice). Each handler
/// calls one use case.
@lazySingleton
class StaffWebPushBloc extends Bloc<StaffWebPushEvent, StaffWebPushState> {
  StaffWebPushBloc(
    this._setUp,
    this._enable,
    this._dismiss,
    this._disable,
  ) : super(const StaffWebPushState()) {
    on<StaffWebPushStartedEvent>(
      (event, emit) => _run(_setUp, emit),
    );
    on<StaffWebPushAllowedEvent>(
      (event, emit) => _run(_enable, emit, busy: true),
    );
    on<StaffWebPushDismissedEvent>(
      (event, emit) => _run(_dismiss, emit),
    );
    on<StaffWebPushSignedOutEvent>(
      (event, emit) => _run(_disable, emit),
    );
  }

  final SetUpStaffWebPushUseCase _setUp;
  final EnableStaffWebPushUseCase _enable;
  final DismissStaffWebPushPromptUseCase _dismiss;
  final DisableStaffWebPushUseCase _disable;

  /// How long signing out waits for the token to be unregistered. The
  /// server also removes it when the session ends, so a slow answer never
  /// holds the staff member back.
  static const signOutWait = Duration(seconds: 3);

  /// Unregisters this browser's token and waits for the answer (at most
  /// [signOutWait]); the shell calls it before an explicit sign-out.
  Future<void> unregisterBeforeSignOut() async {
    final before = state.answers;
    add(const StaffWebPushSignedOutEvent());
    await stream
        .firstWhere((next) => next.answers > before)
        .timeout(signOutWait, onTimeout: () => state);
  }

  Future<void> _run(
    UseCase<WebPushStatus, NoParams> useCase,
    Emitter<StaffWebPushState> emit, {
    bool busy = false,
  }) async {
    if (busy) {
      emit(
        StaffWebPushState(
          status: state.status,
          busy: true,
          answers: state.answers,
        ),
      );
    }
    final result = await useCase(const NoParams());
    if (emit.isDone) return;
    emit(
      StaffWebPushState(
        // A signed-out or failed call keeps the last known status.
        status: result.getOrElse(() => state.status),
        answers: state.answers + 1,
      ),
    );
  }
}
