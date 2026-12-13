import 'dart:async';

import 'package:admin_moderation/src/features/staff_alerts/domain/analytics/staff_alert_events.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// The number of unread alerts of the signed-in staff member, for the badge
/// of the sidebar (BRQ-13 A2). It asks for the unread alerts only and reads
/// the count the server returns, so it fetches one item at most. The shell
/// asks on a timer, so the request is a background one: it must not keep an
/// unattended tab signed in (BRQ-13 A16, R11).
@lazySingleton
class GetUnreadStaffAlertCountUseCase extends UseCase<int, NoParams> {
  GetUnreadStaffAlertCountUseCase(this._repository, this._session);

  final StaffAlertRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<int> call(NoParams params) async {
    final source = '$runtimeType.call';
    if (_session.currentStaff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    final result = await _repository.list(
      page: 1,
      limit: 1,
      unreadOnly: true,
      background: true,
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => StaffAlertUseCaseEvent.failure(
            'unread_count',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (page) => StaffAlertUseCaseEvent.success(
            'unread_count',
            properties: {'unread': page.unreadCount},
          ),
        ),
      ),
    );
    return result.map((page) => page.unreadCount);
  }
}
