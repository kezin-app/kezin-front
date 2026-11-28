import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/profile_tab_shell_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/user_data_registration_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/user_profile_edit_screen.dart';
import 'package:client_profile/src/features/sessions/presentation/screens/sessions_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_profile_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientProfileRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientProfileRootRoutes,
    ...clientProfileFeatureRoutes,
  ];
}

final List<AutoRoute> clientProfileRootRoutes = [
  AutoRoute(
    page: UserDataRegistrationRoute.page,
    path: ClientProfileNavigationPaths.register,
  ),
  AutoRoute(
    page: AccountRestrictedRoute.page,
    path: ClientProfileNavigationPaths.restricted,
  ),
  AutoRoute(
    page: AccountDeletionRoute.page,
    path: ClientProfileNavigationPaths.deletion,
  ),
];

final List<AutoRoute> clientProfileFeatureRoutes = [
  AutoRoute(
    page: ProfileTabShellRoute.page,
    path: ClientProfileNavigationPaths.profile,
    children: [
      AutoRoute(
        page: UserProfileEditRoute.page,
        path: ClientProfileNavigationPaths.profileEdit,
      ),
      AutoRoute(
        page: SessionsRoute.page,
        path: ClientProfileNavigationPaths.sessions,
      ),
    ],
  ),
];
