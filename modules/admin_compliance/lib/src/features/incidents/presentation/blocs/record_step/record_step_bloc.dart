import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/record_incident_step_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'record_step_event.dart';

/// Records a step or a note from its dialog (BRQ-13 S5 step 3, R6).
@injectable
class RecordStepBloc extends Bloc<RecordStepEvent, IncidentMutationState> {
  RecordStepBloc(this._recordIncidentStepUseCase)
    : super(const IncidentMutationState()) {
    on<RecordStepSubmittedEvent>(_submit);
    on<RecordStepResetEvent>(
      (event, emit) => emit(const IncidentMutationState()),
    );
  }

  final RecordIncidentStepUseCase _recordIncidentStepUseCase;

  Future<void> _submit(
    RecordStepSubmittedEvent event,
    Emitter<IncidentMutationState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const IncidentMutationState(status: StateStatus.loading()));
    final result = await _recordIncidentStepUseCase(
      RecordIncidentStepParams(
        incidentId: event.incidentId,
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
