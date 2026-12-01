import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads one incident with its checklist, step log and notices (BRQ-13 S5
/// steps 2-3, 4.7). Super admin and admin only.
@lazySingleton
class GetIncidentUseCase extends UseCase<Incident, String> {
  GetIncidentUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<Incident> call(String params) async {
    final refusal = IncidentAccess.refusal(
      _session.currentStaff,
      '$runtimeType.call',
    );
    if (refusal != null) return Left(refusal);
    return trackComplianceResult(
      'get_incident',
      await _repository.get(params),
    );
  }
}
