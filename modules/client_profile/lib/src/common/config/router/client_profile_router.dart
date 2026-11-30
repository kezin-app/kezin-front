import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/config/constants/client_profile_navigation_paths.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:client_profile/src/features/data_export/presentation/screens/data_export_screen.dart';
import 'package:client_profile/src/features/delete_account/presentation/screens/delete_account_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/my_requests_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/request_detail_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/profile_tab_shell_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/user_data_registration_screen.dart';
import 'package:client_profile/src/features/profile/presentation/screens/user_profile_edit_screen.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:client_profile/src/features/public_profile/presentation/screens/public_profile_screen.dart';
import 'package:client_profile/src/features/sessions/presentation/screens/sessions_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_profile_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientProfileRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientProfilePublicRoutes,
    ...clientProfileRootRoutes,
    ...clientProfileFeatureRoutes,
  ];
}

/// Over the whole app, pushed by the `ProfileRouteContract` opener of the
/// client app for a signed-in viewer (Story 102.2, D2).
final List<AutoRoute> clientProfilePublicRoutes = [
  AutoRoute(
    page: PublicProfileRoute.page,
    path: ClientProfileNavigationPaths.publicProfile,
  ),
  AutoRoute(
    page: MyRequestsRoute.page,
    path: ClientProfileNavigationPaths.myRequests,
  ),
  AutoRoute(
    page: RequestDetailRoute.page,
    path: ClientProfileNavigationPaths.requestDetail,
  ),
  AutoRoute(
    page: DataExportRoute.page,
    path: ClientProfileNavigationPaths.dataExport,
  ),
  AutoRoute(
    page: DeleteAccountRoute.page,
    path: ClientProfileNavigationPaths.deleteAccount,
  ),
];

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
        page: ProfileEditorRoute.page,
        path: ClientProfileNavigationPaths.profileEditor,
      ),
      AutoRoute(
        page: SessionsRoute.page,
        path: ClientProfileNavigationPaths.sessions,
      ),
    ],
  ),
];
