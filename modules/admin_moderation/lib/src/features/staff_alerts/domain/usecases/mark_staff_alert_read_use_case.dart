import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/staff_alerts/domain/analytics/staff_alert_events.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert_links.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Marks an alert read for the signed-in staff member when it is opened
/// (BRQ-13 A2). Read state is per staff member and the call is idempotent.
/// A blank id is refused before any request as `VALIDATION_ERROR`. Every
/// role may mark its own alerts read.
@lazySingleton
class MarkStaffAlertReadUseCase extends UseCase<StaffAlert, String> {
  MarkStaffAlertReadUseCase(this._repository, this._session);

  final StaffAlertRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StaffAlert> call(String params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    final alertId = params.trim();
    if (alertId.isEmpty) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 422,
          errorCode: 'VALIDATION_ERROR',
          details: const FailureDetails(statusCode: 422),
        ),
      );
    }
    final result = await _repository.markRead(alertId);
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => StaffAlertUseCaseEvent.failure(
            'mark_read',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (alert) => StaffAlertUseCaseEvent.success(
            'mark_read',
            properties: {'alert_type': alert.type.value},
          ),
        ),
      ),
    );
    return result.map(
      (alert) => alert.withLink(StaffAlertLinks.resolve(alert, staff.role)),
    );
  }
}
