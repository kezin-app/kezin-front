import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/usecases/set_up_password_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'password_setup_event.dart';
part 'password_setup_state.dart';

@injectable
class PasswordSetupBloc extends Bloc<PasswordSetupEvent, PasswordSetupState> {
  PasswordSetupBloc(this._setUpPasswordUseCase, @factoryParam String? token)
    : super(
        PasswordSetupState(
          token: token ?? '',
          linkInvalid: !_setUpPasswordUseCase.isWellFormedToken(token),
        ),
      ) {
    on<PasswordSetupPasswordChangedEvent>(_onPasswordChanged);
    on<PasswordSetupConfirmationChangedEvent>(_onConfirmationChanged);
    on<PasswordSetupSubmittedEvent>(_onSubmitted);
  }

  final SetUpPasswordUseCase _setUpPasswordUseCase;

  void _onPasswordChanged(
    PasswordSetupPasswordChangedEvent event,
    Emitter<PasswordSetupState> emit,
  ) => emit(state.copyWith(password: event.password, failure: null));

  void _onConfirmationChanged(
    PasswordSetupConfirmationChangedEvent event,
    Emitter<PasswordSetupState> emit,
  ) => emit(state.copyWith(confirmation: event.confirmation, failure: null));

  Future<void> _onSubmitted(
    PasswordSetupSubmittedEvent event,
    Emitter<PasswordSetupState> emit,
  ) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: const StateStatus.loading(), failure: null));

    final result = await _setUpPasswordUseCase(
      SetUpPasswordParams(
        token: state.token,
        password: state.password,
        confirmation: state.confirmation,
      ),
    );
    result.fold(
      (failure) => emit(
        failure is PasswordSetupValidationFailure
            // Nothing was sent: the entries stay for correction.
            ? state.copyWith(
                status: const StateStatus.initial(),
                failure: failure,
              )
            : state.copyWith(
                password: '',
                confirmation: '',
                status: StateStatus.error(failure),
                failure: failure,
                linkInvalid: failure is SetupTokenInvalidFailure,
              ),
      ),
      (_) => emit(
        state.copyWith(
          password: '',
          confirmation: '',
          status: const StateStatus.success(),
        ),
      ),
    );
  }
}
