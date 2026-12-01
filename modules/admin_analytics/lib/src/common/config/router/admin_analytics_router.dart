import 'package:admin_analytics/src/features/metrics/presentation/screens/admin_metrics_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_analytics_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminAnalyticsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminAnalyticsRoutes;
}

/// The host of the metrics section: an empty page with the section's own
/// router, so the section keeps its own stack of screens while the user is in
/// another section.
const adminAnalyticsShellRoute = EmptyShellRoute('AdminAnalyticsShellRoute');

/// The metrics section, under the path segment of `AdminSection.metrics`:
/// the section's host route with its screens below it. `apps/admin_app` lists
/// it among the shell's children and as one of the shell's tabs
/// (`AdminAppRouter.sectionTabs`) before the `:section` catch-all; the
/// shell's role gate covers it (Support does not see the section).
final List<AutoRoute> adminAnalyticsRoutes = [
  AutoRoute(
    page: adminAnalyticsShellRoute.page,
    path: AdminSection.metrics.segment,
    children: [
      AutoRoute(
        page: AdminMetricsRoute.page,
        path: AdminAnalyticsPaths.metricsSegment,
        initial: true,
      ),
    ],
  ),
];

/// The paths of the metrics section under `/home`: the metrics screen is the
/// section's own segment, the rest are below it.
abstract final class AdminAnalyticsPaths {
  /// The segments below the section's own, in its router.
  static const metricsSegment = '';

  /// The absolute paths of the screens.
  static const metrics = '/home/metrics';
}
