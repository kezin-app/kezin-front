import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the working-day overrides of the official Kazakhstan calendar:
/// holidays and transferred working days (BRQ-13 R2, AC2). Every staff role
/// reads them (support read-only); the result says whether the role may
/// change them.
@lazySingleton
class ListCalendarDaysUseCase extends UseCase<CalendarPage, int> {
  ListCalendarDaysUseCase(this._repository, this._session);

  final ServerConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CalendarPage> call(int params) async {
    final denied = ComplianceGuard.check(
      _session,
      '$runtimeType.call',
      roles: AdminStaffRole.values.toSet(),
    );
    if (denied != null) return Left(denied);
    final canWrite = ComplianceGuard.canWrite(
      _session.currentStaff?.role ?? AdminStaffRole.support,
    );
    final result = await _repository.listCalendarDays(
      page: params < 1 ? 1 : params,
    );
    return trackComplianceResult(
      'list_calendar_days',
      result.map((page) => page.withCanWrite(value: canWrite)),
    );
  }
}
