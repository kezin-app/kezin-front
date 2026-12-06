import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens a case group (duplicate reports on one target, BRQ-13 A3) as the
/// list of its member cases. [caseGroupId] is the queue item's
/// `case_group_id`.
final class AdminCaseGroupRouteContract extends AdminRouteContract {
  const AdminCaseGroupRouteContract({required this.caseGroupId});

  final String caseGroupId;

  @override
  List<Object?> get props => [caseGroupId];
}
