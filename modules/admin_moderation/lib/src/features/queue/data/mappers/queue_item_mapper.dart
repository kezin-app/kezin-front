import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';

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
        AdminReportTargetType.event => ReportTargetType.event,
        AdminReportTargetType.user => ReportTargetType.user,
        AdminReportTargetType.avatar => ReportTargetType.avatar,
        AdminReportTargetType.coverPhoto => ReportTargetType.coverPhoto,
        AdminReportTargetType.message => ReportTargetType.message,
        AdminReportTargetType.invitation => ReportTargetType.invitation,
        AdminReportTargetType.platform => ReportTargetType.platform,
        AdminReportTargetType.photo => ReportTargetType.photo,
      },
      categoryCode: category?.value,
      reviewReasons: [
        for (final reason in reviewReasons) reason._toEntity(),
      ],
      severity: severity?.toEntity(),
      status: status.toEntity(),
      reportsCount: reportsCount,
      deadlines: ReportDeadlines(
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
          : ReportStaffRef(
              userId: staff.userId,
              displayName: staff.displayName,
            ),
    );
  }
}

extension on AdminReportReviewReason {
  EventReviewReason _toEntity() => switch (this) {
    AdminReportReviewReason.pilot => EventReviewReason.pilot,
    AdminReportReviewReason.twoPerson => EventReviewReason.twoPerson,
    AdminReportReviewReason.genderRestricted =>
      EventReviewReason.genderRestricted,
    AdminReportReviewReason.stopWordAmbiguous =>
      EventReviewReason.stopWordAmbiguous,
    AdminReportReviewReason.stopWordAutoHidden =>
      EventReviewReason.stopWordAutoHidden,
    AdminReportReviewReason.postReviewFlagged =>
      EventReviewReason.postReviewFlagged,
    AdminReportReviewReason.stopWordMatch => EventReviewReason.stopWordMatch,
  };
}

extension on AdminReportCaseKind {
  ReportCaseKind toEntity() => switch (this) {
    AdminReportCaseKind.report => ReportCaseKind.report,
    AdminReportCaseKind.appeal => ReportCaseKind.appeal,
    AdminReportCaseKind.guestComplaint => ReportCaseKind.guestComplaint,
    AdminReportCaseKind.eventReview => ReportCaseKind.eventReview,
    AdminReportCaseKind.staffReport => ReportCaseKind.staffReport,
  };
}

extension on AdminReportSeverity {
  ReportSeverity toEntity() => switch (this) {
    AdminReportSeverity.s1 => ReportSeverity.s1,
    AdminReportSeverity.s2 => ReportSeverity.s2,
    AdminReportSeverity.s3 => ReportSeverity.s3,
    AdminReportSeverity.s4 => ReportSeverity.s4,
  };
}

extension on AdminReportCaseStatus {
  ReportCaseStatus toEntity() => switch (this) {
    AdminReportCaseStatus.received => ReportCaseStatus.received,
    AdminReportCaseStatus.triaged => ReportCaseStatus.triaged,
    AdminReportCaseStatus.decided => ReportCaseStatus.decided,
    AdminReportCaseStatus.answered => ReportCaseStatus.answered,
    AdminReportCaseStatus.appealed => ReportCaseStatus.appealed,
    AdminReportCaseStatus.closed => ReportCaseStatus.closed,
  };
}
