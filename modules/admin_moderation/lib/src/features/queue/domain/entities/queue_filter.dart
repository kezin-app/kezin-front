import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_severity.dart';
import 'package:equatable/equatable.dart';

/// The filters of the queue (BRQ-13 S1 step 2). A null field means no
/// filter on it.
final class QueueFilter extends Equatable {
  const QueueFilter({
    this.itemKind,
    this.caseKind,
    this.severity,
    this.status,
    this.assignee = QueueAssigneeFilter.anyone,
    this.overdueOnly = false,
  });

  static const QueueFilter none = QueueFilter();

  final QueueItemKind? itemKind;
  final QueueCaseKind? caseKind;
  final QueueSeverity? severity;
  final QueueCaseStatus? status;
  final QueueAssigneeFilter assignee;
  final bool overdueOnly;

  bool get isActive => this != none;

  /// How many filters are on.
  int get activeCount => [
    itemKind != null,
    caseKind != null,
    severity != null,
    status != null,
    assignee != QueueAssigneeFilter.anyone,
    overdueOnly,
  ].where((on) => on).length;

  @override
  List<Object?> get props => [
    itemKind,
    caseKind,
    severity,
    status,
    assignee,
    overdueOnly,
  ];
}
