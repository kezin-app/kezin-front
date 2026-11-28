import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_deadlines.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_staff_ref.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_target_type.dart';

extension QueuePageMapper on AdminReportQueueItemPageResponse {
  QueuePage toEntity() => QueuePage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

extension QueueItemMapper on AdminReportQueueItem {
  QueueItem toEntity() {
    final staff = assignee;
    return QueueItem(
      itemKind: switch (itemKind) {
        AdminReportQueueItemKind.case2 => QueueItemKind.singleCase,
        AdminReportQueueItemKind.caseGroup => QueueItemKind.caseGroup,
        AdminReportQueueItemKind.invitationFile => QueueItemKind.invitationFile,
      },
      caseId: caseId,
      caseGroupId: caseGroupId,
      caseNumber: caseNumber,
      caseKind: caseKind.toEntity(),
      title: title,
      targetType: switch (targetType) {
        AdminReportTargetType.event => QueueTargetType.event,
        AdminReportTargetType.user => QueueTargetType.user,
        AdminReportTargetType.avatar => QueueTargetType.avatar,
        AdminReportTargetType.coverPhoto => QueueTargetType.coverPhoto,
        AdminReportTargetType.message => QueueTargetType.message,
        AdminReportTargetType.invitation => QueueTargetType.invitation,
        AdminReportTargetType.platform => QueueTargetType.platform,
        AdminReportTargetType.photo => QueueTargetType.photo,
      },
      categoryCode: category?.value,
      severity: severity?.toEntity(),
      status: status.toEntity(),
      reportsCount: reportsCount,
      deadlines: QueueDeadlines(
        createdAt: deadlines.createdAt,
        legalDueAt: deadlines.legalDueAt,
        targetDueAt: deadlines.targetDueAt,
        triageDueAt: deadlines.triageDueAt,
        deadlineAlertedAt: deadlines.deadlineAlertedAt,
        overdueAt: deadlines.overdueAt,
        isOverdue: deadlines.isOverdue,
      ),
      assignee: staff == null
          ? null
          : QueueStaffRef(userId: staff.userId, displayName: staff.displayName),
    );
  }
}

extension on AdminReportCaseKind {
  QueueCaseKind toEntity() => switch (this) {
    AdminReportCaseKind.report => QueueCaseKind.report,
    AdminReportCaseKind.appeal => QueueCaseKind.appeal,
    AdminReportCaseKind.guestComplaint => QueueCaseKind.guestComplaint,
    AdminReportCaseKind.eventReview => QueueCaseKind.eventReview,
    AdminReportCaseKind.staffReport => QueueCaseKind.staffReport,
  };
}

extension on AdminReportSeverity {
  QueueSeverity toEntity() => switch (this) {
    AdminReportSeverity.s1 => QueueSeverity.s1,
    AdminReportSeverity.s2 => QueueSeverity.s2,
    AdminReportSeverity.s3 => QueueSeverity.s3,
    AdminReportSeverity.s4 => QueueSeverity.s4,
  };
}

extension on AdminReportCaseStatus {
  QueueCaseStatus toEntity() => switch (this) {
    AdminReportCaseStatus.received => QueueCaseStatus.received,
    AdminReportCaseStatus.triaged => QueueCaseStatus.triaged,
    AdminReportCaseStatus.decided => QueueCaseStatus.decided,
    AdminReportCaseStatus.answered => QueueCaseStatus.answered,
    AdminReportCaseStatus.appealed => QueueCaseStatus.appealed,
    AdminReportCaseStatus.closed => QueueCaseStatus.closed,
  };
}
