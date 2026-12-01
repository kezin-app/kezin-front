import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the latest and minimum app version of every platform (BRQ-01 S9,
/// R15). Every staff role reads it (support read-only); nobody signed in is
/// unauthorized. The result says whether the role may change the versions.
@lazySingleton
class ListAppVersionsUseCase extends UseCase<AppVersionList, NoParams> {
  ListAppVersionsUseCase(this._repository, this._session);

  final AppConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AppVersionList> call(NoParams params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    final result = await _repository.listVersions();
    return trackComplianceResult(
      'list_app_versions',
      result.map((items) => AppVersionList(items: items, canWrite: canWrite)),
    );
  }
}
