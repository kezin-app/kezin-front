import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the profile of one user for staff (BRQ-13 S3). When it is opened
/// from a case, [caseId] is set and the profile is read with
/// `access_reason = case_review` and that `case_id` (R7, AC8); the owning
/// module (`admin_users`) registers the screen, and until it does the case
/// view shows no link.
final class AdminUserProfileRouteContract extends AdminRouteContract {
  const AdminUserProfileRouteContract({required this.userId, this.caseId});

  final String userId;

  /// The case the profile is opened from, for the access log.
  final String? caseId;

  @override
  List<Object?> get props => [userId, caseId];
}
