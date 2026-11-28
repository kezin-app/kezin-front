import 'package:admin_api/admin_api.dart';

/// The query of `admin_reports_list_queue` in the generated client's types.
class QueueRemoteRequest {
  const QueueRemoteRequest({
    required this.pageNumber,
    required this.limit,
    required this.sortKey,
    required this.sortingMethod,
    this.itemKind,
    this.caseKind,
    this.severity,
    this.status,
    this.assigneeStaffId,
    this.unassigned,
    this.overdueOnly,
  });

  final int pageNumber;
  final int limit;
  final String sortKey;
  final AdminUsersListAccountDeletionsSortingMethod sortingMethod;
  final AdminReportQueueItemKind? itemKind;
  final List<AdminReportCaseKind>? caseKind;
  final List<AdminReportSeverity>? severity;
  final List<AdminReportCaseStatus>? status;
  final String? assigneeStaffId;
  final bool? unassigned;
  final bool? overdueOnly;
}
