import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the tunable server parameters (BRQ-04 S1.5, A14). Every staff role
/// reads them (support read-only); nobody signed in is unauthorized. The
/// result says whether the role may change them.
@lazySingleton
class ListParametersUseCase extends UseCase<ParameterPage, int> {
  ListParametersUseCase(this._repository, this._session);

  final ServerConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<ParameterPage> call(int params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    final result = await _repository.listParameters(
      page: params < 1 ? 1 : params,
    );
    return trackComplianceResult(
      'list_parameters',
      result.map((page) => page.withCanWrite(value: canWrite)),
    );
  }
}
