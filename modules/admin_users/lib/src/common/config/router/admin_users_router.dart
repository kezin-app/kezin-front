import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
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
        path: AdminUsersNavigationPaths.searchSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminUserProfileRoute.page,
        path: AdminUsersPaths.profileSegment,
      ),
      AutoRoute(
        page: AdminStaffAccountsRoute.page,
        path: AdminUsersNavigationPaths.staffSegment,
      ),
      AutoRoute(
        page: AdminAccountDeletionsRoute.page,
        path: AdminUsersNavigationPaths.deletionsSegment,
      ),
      AutoRoute(
        page: AdminDataRequestsRoute.page,
        path: AdminUsersNavigationPaths.dataRequestsSegment,
      ),
    ],
  ),
];
