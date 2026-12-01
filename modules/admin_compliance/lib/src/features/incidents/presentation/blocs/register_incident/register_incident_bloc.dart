import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/register_incident_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'register_incident_event.dart';
part 'register_incident_state.dart';

/// Registers an incident from the registration dialog (BRQ-13 S5 step 1).
@injectable
class RegisterIncidentBloc
    extends Bloc<RegisterIncidentEvent, RegisterIncidentState> {
  RegisterIncidentBloc(this._registerIncidentUseCase)
    : super(const RegisterIncidentState()) {
    on<RegisterIncidentSubmittedEvent>(_submit);
    on<RegisterIncidentResetEvent>(
      (event, emit) => emit(const RegisterIncidentState()),
    );
  }

  final RegisterIncidentUseCase _registerIncidentUseCase;

  Future<void> _submit(
    RegisterIncidentSubmittedEvent event,
    Emitter<RegisterIncidentState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const RegisterIncidentState(status: StateStatus.loading()));
    final result = await _registerIncidentUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(RegisterIncidentState(status: StateStatus.error(failure))),
      (incident) => emit(
        RegisterIncidentState(
          status: const StateStatus.success(),
          saved: incident,
        ),
      ),
    );
  }
}
