import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/constants/client_auth_navigation_paths.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_code_screen.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_phone_screen.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_registration_placeholder_screen.dart';
import 'package:client_auth/src/features/auth/presentation/screens/auth_wrapper_screen.dart';
import 'package:material_ui/material_ui.dart';

part 'client_auth_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAuthRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientAuthRoutes;
}

final List<AutoRoute> clientAuthRoutes = [
  AutoRoute(
    page: AuthWrapperRoute.page,
    path: ClientAuthNavigationPaths.auth,
    children: [
      AutoRoute(
        page: AuthPhoneRoute.page,
        path: ClientAuthNavigationPaths.phone,
        initial: true,
      ),
      AutoRoute(page: AuthCodeRoute.page, path: ClientAuthNavigationPaths.code),
    ],
  ),
  AutoRoute(
    page: AuthRegistrationPlaceholderRoute.page,
    path: ClientAuthNavigationPaths.registration,
  ),
];
