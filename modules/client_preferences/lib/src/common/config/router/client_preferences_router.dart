import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/settings_screen.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/user_preferences_appearance_screen.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/user_preferences_locale_screen.dart';
import 'package:shared/shared.dart';

part 'client_preferences_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientPreferencesRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientPreferencesRoutes;
}

final List<AutoRoute> clientPreferencesRoutes = [
  AutoRoute(
    page: SettingsRoute.page,
    path: ClientPreferencesPaths.settings,
  ),
  AutoRoute(
    page: UserPreferencesAppearanceRoute.page,
    path: ClientPreferencesPaths.appearance,
  ),
  AutoRoute(
    page: UserPreferencesLocaleRoute.page,
    path: ClientPreferencesPaths.locale,
  ),
];
