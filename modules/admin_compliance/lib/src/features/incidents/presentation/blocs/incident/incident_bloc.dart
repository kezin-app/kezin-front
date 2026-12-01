import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'incident_event.dart';
part 'incident_state.dart';

/// One incident on its screen (BRQ-13 S5). The actions of the screen answer
/// with the updated incident, which [IncidentReplacedEvent] puts in place.
@injectable
class IncidentBloc extends Bloc<IncidentEvent, IncidentState> {
  IncidentBloc(this._getIncidentUseCase) : super(const IncidentState()) {
    on<IncidentStartedEvent>(_load);
    on<IncidentRefreshedEvent>(
      (event, emit) => _read(emit, state.incidentId, keep: true),
    );
    on<IncidentReplacedEvent>(
      (event, emit) => emit(
        IncidentState(
          status: const StateStatus.success(),
          incidentId: event.incident.incidentId,
          incident: event.incident,
        ),
      ),
    );
  }

  final GetIncidentUseCase _getIncidentUseCase;

  Future<void> _load(
    IncidentStartedEvent event,
    Emitter<IncidentState> emit,
  ) => _read(emit, event.incidentId, keep: false);

  Future<void> _read(
    Emitter<IncidentState> emit,
    String incidentId, {
    required bool keep,
  }) async {
    emit(
      IncidentState(
        status: const StateStatus.loading(),
        incidentId: incidentId,
        incident: keep ? state.incident : null,
      ),
    );
    final result = await _getIncidentUseCase(incidentId);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        IncidentState(
          status: StateStatus.error(failure),
          incidentId: incidentId,
          incident: keep ? state.incident : null,
        ),
      ),
      (incident) => emit(
        IncidentState(
          status: const StateStatus.success(),
          incidentId: incidentId,
          incident: incident,
        ),
      ),
    );
  }
}
