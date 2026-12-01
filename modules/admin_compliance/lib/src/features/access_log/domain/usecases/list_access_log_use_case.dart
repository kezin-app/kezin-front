import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:admin_compliance/src/features/access_log/domain/repositories/access_log_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListAccessLogParams extends Equatable {
  const ListAccessLogParams({
    this.filter = AccessLogFilter.none,
    this.page = 1,
  });

  final AccessLogFilter filter;
  final int page;

  @override
  List<Object?> get props => [filter, page];
}

/// Searches the access log, newest first (BRQ-13 R7). Only super admin and
/// admin read it (4.2); with another role (or nobody signed in) it makes no
/// request and fails as forbidden, so a moderator's reading is never logged
/// for nothing. The server stays the authority. A filter the server would
/// refuse for its shape is refused before any request as `VALIDATION_ERROR`.
@lazySingleton
class ListAccessLogUseCase
    extends UseCase<LogPage<AccessLogEntry>, ListAccessLogParams> {
  ListAccessLogUseCase(this._repository, this._session);

  static const roles = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

  final AccessLogRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<LogPage<AccessLogEntry>> call(ListAccessLogParams params) async {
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
        (from != null && to != null && to.isBefore(from))) {
      return Left(LogFilterRules.invalid(source));
    }
    final result = await _repository.list(
      filter: AccessLogFilter(
        actorId: filter.actorId.trim(),
        objectType: filter.objectType.trim(),
        objectId: filter.objectId.trim(),
        kind: filter.kind,
        from: from,
        to: to,
      ),
      page: params.page < 1 ? 1 : params.page,
    );
    return trackComplianceResult(
      'list_access_log',
      result,
      properties: {
        'items': result.fold((_) => 0, (page) => page.items.length),
        'filtered': filter.isActive,
      },
    );
  }
}
