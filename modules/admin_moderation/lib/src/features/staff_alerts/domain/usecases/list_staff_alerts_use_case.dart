import 'dart:async';

import 'package:admin_moderation/src/features/staff_alerts/domain/analytics/staff_alert_events.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert_links.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListStaffAlertsParams extends Equatable {
  const ListStaffAlertsParams({this.page = 1, this.unreadOnly = false});

  final int page;
  final bool unreadOnly;

  @override
  List<Object?> get props => [page, unreadOnly];
}

/// Lists the alerts addressed to the signed-in staff member, newest first
/// (BRQ-13 A2, A13, A14, A17; AC3, AC13), and works out where each leads for
/// the role: an alert whose section the role cannot open has no link. The
/// server decides which alerts a role receives and stays the authority: a
/// `403` comes back as a failure.
@lazySingleton
class ListStaffAlertsUseCase
    extends UseCase<StaffAlertPage, ListStaffAlertsParams> {
  ListStaffAlertsUseCase(this._repository, this._session);

  final StaffAlertRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StaffAlertPage> call(ListStaffAlertsParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    final result = await _repository.list(
      page: params.page < 1 ? 1 : params.page,
      unreadOnly: params.unreadOnly,
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            StaffAlertUseCaseEvent.failure(
              'list',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (page) {
        unawaited(
          Analytics.track(
            StaffAlertUseCaseEvent.success(
              'list',
              properties: {
                'items': page.items.length,
                'unread_only': params.unreadOnly,
              },
            ),
          ),
        );
        return Right(
          StaffAlertPage(
            items: [
              for (final alert in page.items)
                alert.withLink(StaffAlertLinks.resolve(alert, staff.role)),
            ],
            page: page.page,
            totalPages: page.totalPages,
            totalItems: page.totalItems,
            unreadCount: page.unreadCount,
          ),
        );
      },
    );
  }
}
