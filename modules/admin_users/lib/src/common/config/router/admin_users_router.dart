import 'package:admin_users/src/features/account_deletions/presentation/screens/admin_account_deletions_screen.dart';
import 'package:admin_users/src/features/data_requests/presentation/screens/admin_data_requests_screen.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/screens/admin_staff_accounts_screen.dart';
import 'package:admin_users/src/features/user_profile/presentation/screens/admin_user_profile_screen.dart';
import 'package:admin_users/src/features/user_search/presentation/screens/admin_user_search_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_users_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminUsersRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminUsersRoutes;
}

/// The host of the users section: an empty page with the section's own
/// router, so the section keeps its own stack of screens (the list, a
/// profile opened from it, …) while the user is in another section.
const adminUsersShellRoute = EmptyShellRoute('AdminUsersShellRoute');

/// The users section, under the path segment of `AdminSection.users`: the
/// section's host route with its screens below it. `apps/admin_app` lists it
/// among the shell's children and as one of the shell's tabs
/// (`AdminAppRouter.sectionTabs`) before the `:section` catch-all; the
/// shell's role gate covers it.
final List<AutoRoute> adminUsersRoutes = [
  AutoRoute(
    page: adminUsersShellRoute.page,
    path: AdminSection.users.segment,
    children: [
      AutoRoute(
        page: AdminUserSearchRoute.page,
        path: AdminUsersPaths.searchSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminUserProfileRoute.page,
        path: '${AdminUsersPaths.profileSegment}/:userId',
      ),
      AutoRoute(
        page: AdminStaffAccountsRoute.page,
        path: AdminUsersPaths.staffSegment,
      ),
      AutoRoute(
        page: AdminAccountDeletionsRoute.page,
        path: AdminUsersPaths.deletionsSegment,
      ),
      AutoRoute(
        page: AdminDataRequestsRoute.page,
        path:
            '${AdminUsersPaths.profileSegment}/:userId/'
            '${AdminUsersPaths.dataRequestsSegment}',
      ),
    ],
  ),
];

/// The paths of the users section under `/home`.
abstract final class AdminUsersPaths {
  /// The segments below the section's own, in its router.
  static const searchSegment = '';

  static const profileSegment = 'profile';
  static const dataRequestsSegment = 'data-requests';
  static const deletionsSegment = 'deletions';
  static const staffSegment = 'staff';

  static const search = 'users';
  static const profile = 'users/profile';

  /// The absolute path of the staff accounts.
  static const staff = '/home/users/$staffSegment';

  /// The absolute path of the deletion monitor.
  static const deletions = '/home/users/$deletionsSegment';

  /// The absolute path of the data-subject requests of a user.
  static String dataRequestsOf(String userId) =>
      '/home/$profile/${Uri.encodeComponent(userId)}/$dataRequestsSegment';

  /// The absolute path of a profile; [caseId] is set when it is opened from
  /// a case.
  static String profileOf(String userId, {String? caseId}) {
    final path = '/home/$profile/${Uri.encodeComponent(userId)}';
    return caseId == null
        ? path
        : '$path?caseId=${Uri.encodeQueryComponent(caseId)}';
  }
}

/// Registers what opens a profile in [registry], so a search row, a case or
/// an event opens it (ADMIN-MODULES.md §4). [open] opens an absolute path of
/// the admin router; `apps/admin_app` passes its own router's.
void registerAdminUsersRoutes(
  AdminRouteRegistry registry,
  void Function(String path) open,
) {
  registry.register<AdminUserProfileRouteContract>(
    (contract) => open(
      AdminUsersPaths.profileOf(contract.userId, caseId: contract.caseId),
    ),
  );
}
