import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads the OpenStreetMap configuration (BRQ-14 S3 step 4, R7, A8). Every
/// staff role reads it (support read-only); the result says whether the role
/// may change it.
@lazySingleton
class GetMapConfigUseCase extends UseCase<MapConfigView, NoParams> {
  GetMapConfigUseCase(this._repository, this._session);

  final AppConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<MapConfigView> call(NoParams params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    final result = await _repository.getMapConfig();
    return trackComplianceResult(
      'get_map_config',
      result.map((config) => MapConfigView(config: config, canWrite: canWrite)),
    );
  }
}
