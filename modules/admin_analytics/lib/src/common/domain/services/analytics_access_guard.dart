import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// What every use case of the metrics section checks before it asks the
/// server: who is signed in, what the role may do and that the period starts
/// before it ends. A refusal comes back without any request (BRQ-13 4.2,
/// R11; Q-ADMIN-SUPPORT-1); the server stays the authority.
@lazySingleton
class AnalyticsAccessGuard {
  AnalyticsAccessGuard(this._session);

  final AdminStaffSessionContract _session;

  /// The access of the signed-in role, or a failure: unauthorized without a
  /// session, `403 FORBIDDEN` for a role that does not see the section or
  /// lacks what [export] / [userCounts] ask for.
  Either<Failure, AnalyticsAccess> check(
    String source, {
    bool export = false,
    bool userCounts = false,
  }) {
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    final access = AnalyticsAccess.of(staff.role);
    if (access == null ||
        (export && !access.canExport) ||
        (userCounts && !access.canViewUserCounts)) {
      return Left(failure(source, 403, 'FORBIDDEN'));
    }
    return Right(access);
  }

  /// `ANALYTICS_RANGE_INVALID` when [period] starts after it ends.
  Failure? checkPeriod(String source, AnalyticsPeriod period) =>
      period.isValid ? null : failure(source, 422, 'ANALYTICS_RANGE_INVALID');

  static AdminApiFailure failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
