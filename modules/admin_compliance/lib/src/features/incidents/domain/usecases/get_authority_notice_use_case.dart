import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads the notice to the authorized body, prefilled from the incident in
/// Russian and Kazakh (BRQ-13 S5 step 2, R10). Staff send it outside the app
/// and then record the "notify authority" step. Super admin and admin only.
@lazySingleton
class GetAuthorityNoticeUseCase extends UseCase<AuthorityNotice, String> {
  GetAuthorityNoticeUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AuthorityNotice> call(String params) async {
    final refusal = IncidentAccess.refusal(
      _session.currentStaff,
      '$runtimeType.call',
    );
    if (refusal != null) return Left(refusal);
    return trackComplianceResult(
      'get_authority_notice',
      await _repository.authorityNotice(params),
    );
  }
}
