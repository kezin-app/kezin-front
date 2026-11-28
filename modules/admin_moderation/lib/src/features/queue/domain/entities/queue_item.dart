import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_deadlines.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_staff_ref.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_target_type.dart';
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
  });

  final QueueItemKind itemKind;

  /// Set for a single case.
  final String? caseId;

  /// Set for a case group and an invitation file (`case_group_id`, D-36):
  /// the group opens as the list of its member cases.
  final String? caseGroupId;
  final String? caseNumber;
  final QueueCaseKind caseKind;

  /// The target label from the snapshot (event title, display name).
  final String title;
  final QueueTargetType targetType;

  /// The report category code, `r1` to `r17`.
  final String? categoryCode;
  final QueueSeverity? severity;
  final QueueCaseStatus status;

  /// Member cases of a group or file; 1 for a single case.
  final int reportsCount;
  final QueueDeadlines deadlines;
  final QueueStaffRef? assignee;

  /// Tells the item apart in a list: the case id or the group id.
  String get id => caseId ?? caseGroupId ?? title;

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
  ];
}
