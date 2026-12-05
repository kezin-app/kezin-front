import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/repositories/action_log_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListActionLogParams extends Equatable {
  const ListActionLogParams({
    this.filter = ActionLogFilter.none,
    this.page = 1,
  });

  final ActionLogFilter filter;
  final int page;

  @override
  List<Object?> get props => [filter, page];
}

/// Searches the staff action log, newest first (BRQ-13 R6, A17, AC6, AC13;
/// Q-AUDITS-1). Super admin, admin and moderator read it; with another role
/// (or nobody signed in) it makes no request and fails as forbidden, the
/// server stays the authority. A filter the server would refuse for its shape
/// (an identifier that is not a UUID, an action that is not a whole dotted
/// code, a module that is not a module name, a range that ends before it
/// starts) is refused before any request as `VALIDATION_ERROR`. The server
/// matches the action and module exactly.
@lazySingleton
class ListActionLogUseCase
    extends UseCase<LogPage<ActionLogEntry>, ListActionLogParams> {
  ListActionLogUseCase(this._repository, this._session);

  static const roles = {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
  };

  /// The shape of an action code, for example `reports.case.replied`.
  static final actionCode = RegExp(r'^[a-z_]+\.[a-z_]+\.[a-z_]+$');

  /// The shape of a module name, for example `reports`.
  static final moduleName = RegExp(r'^[a-z_]+$');

  static bool _matchesOrEmpty(RegExp shape, String value, int maxLength) {
    final text = value.trim();
    return text.isEmpty || (text.length <= maxLength && shape.hasMatch(text));
  }

  final ActionLogRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LogPage<ActionLogEntry>> call(ListActionLogParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (!roles.contains(staff.role)) {
      return Left(LogFilterRules.forbidden(source));
    }
    final filter = params.filter;
    final from = filter.from;
    final to = filter.to;
    if (!LogFilterRules.isUuidOrEmpty(filter.actorId) ||
        !LogFilterRules.isUuidOrEmpty(filter.objectId) ||
        !LogFilterRules.isUuidOrEmpty(filter.caseId) ||
        !_matchesOrEmpty(actionCode, filter.action, 80) ||
        !_matchesOrEmpty(moduleName, filter.module, 32) ||
        filter.objectType.trim().length > 40 ||
        (from != null && to != null && to.isBefore(from))) {
      return Left(LogFilterRules.invalid(source));
    }
    final result = await _repository.list(
      filter: ActionLogFilter(
        actorId: filter.actorId.trim(),
        action: filter.action.trim(),
        module: filter.module.trim(),
        objectType: filter.objectType.trim(),
        objectId: filter.objectId.trim(),
        caseId: filter.caseId.trim(),
        emergencyOnly: filter.emergencyOnly,
        from: from,
        to: to,
      ),
      page: params.page < 1 ? 1 : params.page,
    );
    return trackComplianceResult(
      'list_action_log',
      result,
      properties: {
        'items': result.fold((_) => 0, (page) => page.items.length),
        'emergency_only': filter.emergencyOnly,
        'filtered': filter.isActive,
      },
    );
  }
}
