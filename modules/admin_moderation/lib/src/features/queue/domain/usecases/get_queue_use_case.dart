import 'dart:async';

import 'package:admin_moderation/src/features/queue/domain/analytics/queue_events.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/queue_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class GetQueueParams extends Equatable {
  const GetQueueParams({required this.filter, this.page = 1});

  final QueueFilter filter;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [filter, page];
}

/// Loads one page of the moderation queue, nearest legal deadline first
/// (BRQ-13 S1, R1). "Assigned to me" is resolved here from the signed-in
/// staff member; with nobody signed in it fails as unauthorized without a
/// request. Every role may read the queue (support read-only); the server
/// stays the authority and a `403` comes back as a failure.
@lazySingleton
class GetQueueUseCase extends UseCase<QueuePage, GetQueueParams> {
  GetQueueUseCase(this._repository, this._session);

  final QueueRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<QueuePage> call(GetQueueParams params) async {
    final source = '$runtimeType.call';
    String? assigneeStaffId;
    if (params.filter.assignee == QueueAssigneeFilter.me) {
      final staff = _session.currentStaff;
      if (staff == null) {
        return Left(UnauthorizedFailure(source: source));
      }
      assigneeStaffId = staff.userId;
    }
    final result = await _repository.listQueue(
      filter: params.filter,
      page: params.page < 1 ? 1 : params.page,
      assigneeStaffId: assigneeStaffId,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          GetQueueUseCaseEvent.failure(
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (page) => unawaited(
        Analytics.track(
          GetQueueUseCaseEvent.success(
            properties: {
              'items': page.items.length,
              'filters': params.filter.activeCount,
            },
          ),
        ),
      ),
    );
    final role = _session.currentStaff?.role;
    final canRegister = role != null && role != AdminStaffRole.support;
    return result.map((page) => page.withCanRegister(canRegister: canRegister));
  }
}
