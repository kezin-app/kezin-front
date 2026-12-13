import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:equatable/equatable.dart';

/// One row of the moderation queue (`AdminReportQueueItem`, BRQ-13 S1).
final class QueueItem extends Equatable {
  const QueueItem({
    required this.itemKind,
    required this.caseKind,
    required this.title,
    required this.targetType,
    required this.status,
    required this.reportsCount,
    required this.deadlines,
    this.caseId,
    this.caseGroupId,
    this.caseNumber,
    this.categoryCode,
    this.severity,
    this.assignee,
    this.reviewReasons = const [],
  });

  final QueueItemKind itemKind;

  /// Set for a single case.
  final String? caseId;

  /// Set for a case group and an invitation file (`case_group_id`, D-36):
  /// the group opens as the list of its member cases.
  final String? caseGroupId;
  final String? caseNumber;
  final ReportCaseKind caseKind;

  /// The target label from the snapshot (event title, display name).
  final String title;
  final ReportTargetType targetType;

  /// The report category code, `r1` to `r17`.
  final String? categoryCode;
  final ReportSeverity? severity;
  final ReportCaseStatus status;

  /// Member cases of a group or file; 1 for a single case.
  final int reportsCount;
  final ReportDeadlines deadlines;
  final ReportStaffRef? assignee;

  /// Tells the item apart in a list: the case id or the group id.
  String get id => caseId ?? caseGroupId ?? title;

  /// Why the event is in review; empty for every other kind (BRQ-13 R1,
  /// R3).
  final List<EventReviewReason> reviewReasons;

  @override
  List<Object?> get props => [
    itemKind,
    caseId,
    caseGroupId,
    caseNumber,
    caseKind,
    title,
    targetType,
    categoryCode,
    severity,
    status,
    reportsCount,
    deadlines,
    assignee,
    reviewReasons,
  ];
}
