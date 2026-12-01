import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/close_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'close_incident_event.dart';

/// Closes an incident from its dialog (BRQ-13 S5 step 4, A14).
@injectable
class CloseIncidentBloc
    extends Bloc<CloseIncidentEvent, IncidentMutationState> {
  CloseIncidentBloc(this._closeIncidentUseCase)
    : super(const IncidentMutationState()) {
    on<CloseIncidentSubmittedEvent>(_submit);
    on<CloseIncidentResetEvent>(
      (event, emit) => emit(const IncidentMutationState()),
    );
  }

  final CloseIncidentUseCase _closeIncidentUseCase;

  Future<void> _submit(
    CloseIncidentSubmittedEvent event,
    Emitter<IncidentMutationState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const IncidentMutationState(status: StateStatus.loading()));
    final result = await _closeIncidentUseCase(
      CloseIncidentParams(
        incidentId: event.incidentId,
        classification: event.classification,
        request: event.request,
      ),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(IncidentMutationState(status: StateStatus.error(failure))),
      (incident) => emit(
        IncidentMutationState(
          status: const StateStatus.success(),
          saved: incident,
        ),
      ),
    );
  }
}
