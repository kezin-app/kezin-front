import 'package:auto_route/auto_route.dart';
import 'package:client_feed/src/common/config/constants/client_feed_navigation_paths.dart';
import 'package:client_feed/src/features/onboarding/presentation/screens/onboarding_screen.dart';

part 'client_feed_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientFeedRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientFeedRoutes;
}

/// Over the whole app: the optional guest onboarding (Story 103.1).
final List<AutoRoute> clientFeedRoutes = [
  AutoRoute(
    page: OnboardingRoute.page,
    path: ClientFeedNavigationPaths.onboarding,
  ),
];
