import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Applies a moderation action to one user from the user's profile, without
/// a case to start from (BRQ-13 S3 step 2, S2; Q12, D-21). The owning
/// module (`admin_moderation`) registers it: it opens a `staff_report` case
/// on [userId] in the background and then the action dialog on that case, so
/// the moderator never fills a case form. Until it is registered the
/// profile shows no action.
final class AdminUserActionRouteContract extends AdminRouteContract {
  const AdminUserActionRouteContract({required this.userId});

  final String userId;

  @override
  List<Object?> get props => [userId];
}
