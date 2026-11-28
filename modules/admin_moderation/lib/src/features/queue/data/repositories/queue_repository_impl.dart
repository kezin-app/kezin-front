import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/mappers/queue_item_mapper.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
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
            ReportCaseKind.report => [AdminReportCaseKind.report],
            ReportCaseKind.appeal => [AdminReportCaseKind.appeal],
            ReportCaseKind.guestComplaint => [
              AdminReportCaseKind.guestComplaint,
            ],
            ReportCaseKind.eventReview => [AdminReportCaseKind.eventReview],
            ReportCaseKind.staffReport => [AdminReportCaseKind.staffReport],
            null => null,
          },
          severity: switch (filter.severity) {
            ReportSeverity.s1 => [AdminReportSeverity.s1],
            ReportSeverity.s2 => [AdminReportSeverity.s2],
            ReportSeverity.s3 => [AdminReportSeverity.s3],
            ReportSeverity.s4 => [AdminReportSeverity.s4],
            null => null,
          },
          status: switch (filter.status) {
            ReportCaseStatus.received => [AdminReportCaseStatus.received],
            ReportCaseStatus.triaged => [AdminReportCaseStatus.triaged],
            ReportCaseStatus.decided => [AdminReportCaseStatus.decided],
            ReportCaseStatus.answered => [AdminReportCaseStatus.answered],
            ReportCaseStatus.appealed => [AdminReportCaseStatus.appealed],
            ReportCaseStatus.closed => [AdminReportCaseStatus.closed],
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
