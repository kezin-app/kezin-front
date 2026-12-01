import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the security incidents with their authority deadline, sorted by
/// discovery time or by deadline (BRQ-13 S5, R10; AC11). Super admin and
/// admin only: with another role (or nobody signed in) it makes no request
/// and fails as forbidden. The deadlines and the overdue flag are the
/// server's.
@lazySingleton
class ListIncidentsUseCase
    extends UseCase<LogPage<IncidentSummary>, IncidentListQuery> {
  ListIncidentsUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LogPage<IncidentSummary>> call(IncidentListQuery params) async {
    final refusal = IncidentAccess.refusal(
      _session.currentStaff,
      '$runtimeType.call',
    );
    if (refusal != null) return Left(refusal);
    final result = await _repository.list(
      IncidentListQuery(
        page: params.page < 1 ? 1 : params.page,
        status: params.status,
        sortKey: params.sortKey,
        ascending: params.ascending,
      ),
    );
    return trackComplianceResult(
      'list_incidents',
      result,
      properties: {
        'items': result.fold((_) => 0, (page) => page.items.length),
        'sort_key': params.sortKey.value,
        'filtered': params.status != null,
      },
    );
  }
}
