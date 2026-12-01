import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class RecordIncidentStepParams extends Equatable {
  const RecordIncidentStepParams({
    required this.incidentId,
    required this.request,
  });

  final String incidentId;
  final RecordStepRequest request;

  @override
  List<Object?> get props => [incidentId, request];
}

/// Marks a checklist step done with its time and evidence, or adds a note
/// that remarks on or corrects an earlier entry (BRQ-13 S5 step 3, R6, A14).
/// Super admin and admin only. Before any request it refuses: "notify users"
/// (the notice records it), "assess" without a classification
/// (`INCIDENT_CLASSIFICATION_REQUIRED`), "assess" with "not assessed yet",
/// a note without a text, and texts over the contract's limits
/// (`VALIDATION_ERROR`). The order of the steps and a closed incident are the
/// server's to judge (`INCIDENT_STEP_ORDER_INVALID`, `INCIDENT_CLOSED`).
@lazySingleton
class RecordIncidentStepUseCase
    extends UseCase<Incident, RecordIncidentStepParams> {
  RecordIncidentStepUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<Incident> call(RecordIncidentStepParams params) async {
    final source = '$runtimeType.call';
    final refusal = IncidentAccess.refusal(_session.currentStaff, source);
    if (refusal != null) return Left(refusal);

    final request = params.request;
    final note = LogFilterRules.text(request.note);
    final evidence = LogFilterRules.text(request.evidenceRef);
    final classification = request.classification;
    if (request.kind == IncidentStepKind.notifyUsers ||
        (request.kind == IncidentStepKind.note && note == null) ||
        (note != null && note.length > IncidentStepRules.noteMax) ||
        (evidence != null && evidence.length > IncidentStepRules.evidenceMax)) {
      return Left(IncidentAccess.refused(source, 422, 'VALIDATION_ERROR'));
    }
    if (request.kind == IncidentStepKind.assess &&
        (classification == null ||
            classification == IncidentClassification.undetermined)) {
      return Left(
        IncidentAccess.refused(
          source,
          422,
          'INCIDENT_CLASSIFICATION_REQUIRED',
        ),
      );
    }
    final result = await _repository.recordStep(
      params.incidentId,
      RecordStepRequest(
        kind: request.kind,
        doneAt: request.doneAt,
        note: note,
        evidenceRef: evidence,
        // Only "assess" carries a classification.
        classification: request.kind == IncidentStepKind.assess
            ? classification
            : null,
      ),
    );
    return trackComplianceResult(
      'record_incident_step',
      result,
      properties: {
        'kind': request.kind.value,
        'has_evidence': evidence != null,
      },
    );
  }
}
