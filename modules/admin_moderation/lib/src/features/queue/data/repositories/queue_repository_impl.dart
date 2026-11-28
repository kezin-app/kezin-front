import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/mappers/queue_item_mapper.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/queue_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: QueueRepository)
class QueueRepositoryImpl implements QueueRepository {
  QueueRepositoryImpl(this._remoteDataSource);

  /// Items per page.
  static const pageSize = 20;

  /// The queue is always sorted by the legal deadline, nearest first, so
  /// overdue items lead (BRQ-13 S1 step 2).
  static const sortKey = 'legal_due_at';

  final QueueRemoteDataSource _remoteDataSource;

  @override
  FutureEither<QueuePage> listQueue({
    required QueueFilter filter,
    required int page,
    String? assigneeStaffId,
  }) async {
    final source = '$runtimeType.listQueue';
    try {
      final response = await _remoteDataSource.listQueue(
        QueueRemoteRequest(
          pageNumber: page,
          limit: pageSize,
          sortKey: sortKey,
          sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
          itemKind: switch (filter.itemKind) {
            QueueItemKind.singleCase => AdminReportQueueItemKind.case2,
            QueueItemKind.caseGroup => AdminReportQueueItemKind.caseGroup,
            QueueItemKind.invitationFile =>
              AdminReportQueueItemKind.invitationFile,
            null => null,
          },
          caseKind: switch (filter.caseKind) {
            QueueCaseKind.report => [AdminReportCaseKind.report],
            QueueCaseKind.appeal => [AdminReportCaseKind.appeal],
            QueueCaseKind.guestComplaint => [
              AdminReportCaseKind.guestComplaint,
            ],
            QueueCaseKind.eventReview => [AdminReportCaseKind.eventReview],
            QueueCaseKind.staffReport => [AdminReportCaseKind.staffReport],
            null => null,
          },
          severity: switch (filter.severity) {
            QueueSeverity.s1 => [AdminReportSeverity.s1],
            QueueSeverity.s2 => [AdminReportSeverity.s2],
            QueueSeverity.s3 => [AdminReportSeverity.s3],
            QueueSeverity.s4 => [AdminReportSeverity.s4],
            null => null,
          },
          status: switch (filter.status) {
            QueueCaseStatus.received => [AdminReportCaseStatus.received],
            QueueCaseStatus.triaged => [AdminReportCaseStatus.triaged],
            QueueCaseStatus.decided => [AdminReportCaseStatus.decided],
            QueueCaseStatus.answered => [AdminReportCaseStatus.answered],
            QueueCaseStatus.appealed => [AdminReportCaseStatus.appealed],
            QueueCaseStatus.closed => [AdminReportCaseStatus.closed],
            null => null,
          },
          assigneeStaffId: filter.assignee == QueueAssigneeFilter.me
              ? assigneeStaffId
              : null,
          unassigned: filter.assignee == QueueAssigneeFilter.unassigned
              ? true
              : null,
          overdueOnly: filter.overdueOnly ? true : null,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
