import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/register_case_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'case_registration_event.dart';
part 'case_registration_state.dart';

@injectable
class CaseRegistrationBloc
    extends Bloc<CaseRegistrationEvent, CaseRegistrationState> {
  CaseRegistrationBloc(this._registerCaseUseCase)
    : super(const CaseRegistrationState()) {
    on<CaseRegistrationSubmittedEvent>(_register);
  }

  final RegisterCaseUseCase _registerCaseUseCase;

  Future<void> _register(
    CaseRegistrationSubmittedEvent event,
    Emitter<CaseRegistrationState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const CaseRegistrationState(status: StateStatus.loading()));
    final result = await _registerCaseUseCase(event.registration);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(CaseRegistrationState(status: StateStatus.error(failure))),
      (registered) => emit(
        CaseRegistrationState(
          status: const StateStatus.success(),
          registered: registered,
        ),
      ),
    );
  }
}
