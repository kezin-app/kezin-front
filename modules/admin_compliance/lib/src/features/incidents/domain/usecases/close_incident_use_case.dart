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

class CloseIncidentParams extends Equatable {
  const CloseIncidentParams({
    required this.incidentId,
    required this.classification,
    required this.request,
  });

  final String incidentId;

  /// What the assessment of the incident found; it decides whether the
  /// justification is asked.
  final IncidentClassification classification;
  final CloseIncidentRequest request;

  @override
  List<Object?> get props => [incidentId, classification, request];
}

/// Closes an incident with its root cause and fix, or as "not a
/// personal-data breach" with its justification and without authority
/// notification (BRQ-13 S5 step 4, A14, R6). Super admin and admin only.
/// The root cause and the fix are trimmed and must be 5 to 4000 characters;
/// for an incident assessed as not a breach the justification is required
/// (5 to 4000) and for any other it is not sent; otherwise the request is
/// refused before it is made as `VALIDATION_ERROR`. Whether the steps are
/// complete (`INCIDENT_STEPS_INCOMPLETE`) and whether the incident is
/// already closed (`INCIDENT_CLOSED`) are the server's to judge.
@lazySingleton
class CloseIncidentUseCase extends UseCase<Incident, CloseIncidentParams> {
  CloseIncidentUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  static bool _valid(String? text) =>
      text != null &&
      text.length >= IncidentCloseRules.textMin &&
      text.length <= IncidentCloseRules.textMax;

  @override
  FutureEither<Incident> call(CloseIncidentParams params) async {
    final source = '$runtimeType.call';
    final refusal = IncidentAccess.refusal(_session.currentStaff, source);
    if (refusal != null) return Left(refusal);

    final request = params.request;
    final rootCause = request.rootCause.trim();
    final fix = request.fix.trim();
    final notBreach =
        params.classification == IncidentClassification.notPersonalDataBreach;
    final justification = notBreach
        ? LogFilterRules.text(request.notBreachJustification)
        : null;
    if (!_valid(rootCause) ||
        !_valid(fix) ||
        (notBreach && !_valid(justification))) {
      return Left(IncidentAccess.refused(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.close(
      params.incidentId,
      CloseIncidentRequest(
        rootCause: rootCause,
        fix: fix,
        notBreachJustification: justification,
      ),
    );
    return trackComplianceResult(
      'close_incident',
      result,
      properties: {'not_breach': notBreach},
    );
  }
}
