import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/repositories/action_log_repository.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads one entry of the action log with its details and chain hash
/// (BRQ-13 R6, AC6; D-28). The same roles as the list.
@lazySingleton
class GetActionLogEntryUseCase extends UseCase<ActionLogEntry, String> {
  GetActionLogEntryUseCase(this._repository, this._session);

  final ActionLogRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<ActionLogEntry> call(String params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (!ListActionLogUseCase.roles.contains(staff.role)) {
      return Left(LogFilterRules.forbidden(source));
    }
    return trackComplianceResult(
      'get_action_log_entry',
      await _repository.get(params),
    );
  }
}
