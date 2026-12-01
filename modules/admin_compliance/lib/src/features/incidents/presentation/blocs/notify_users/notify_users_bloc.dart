import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/notify_incident_users_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'notify_users_event.dart';

/// Sends the incident notice to users from its dialog (BRQ-13 S5 step 3,
/// AC11).
@injectable
class NotifyUsersBloc extends Bloc<NotifyUsersEvent, IncidentMutationState> {
  NotifyUsersBloc(this._notifyIncidentUsersUseCase)
    : super(const IncidentMutationState()) {
    on<NotifyUsersSubmittedEvent>(_submit);
    on<NotifyUsersResetEvent>(
      (event, emit) => emit(const IncidentMutationState()),
    );
  }

  final NotifyIncidentUsersUseCase _notifyIncidentUsersUseCase;

  Future<void> _submit(
    NotifyUsersSubmittedEvent event,
    Emitter<IncidentMutationState> emit,
  ) async {
    // One send at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const IncidentMutationState(status: StateStatus.loading()));
    final result = await _notifyIncidentUsersUseCase(
      NotifyIncidentUsersParams(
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
