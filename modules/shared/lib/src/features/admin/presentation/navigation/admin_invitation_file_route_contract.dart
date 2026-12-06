import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the invitation-report file of one sender (BRQ-13 S9). [groupId] is
/// the queue item's `case_group_id`.
final class AdminInvitationFileRouteContract extends AdminRouteContract {
  const AdminInvitationFileRouteContract({required this.groupId});

  final String groupId;

  @override
  List<Object?> get props => [groupId];
}
