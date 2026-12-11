import 'package:admin_analytics/src/common/config/constants/admin_analytics_navigation_paths.dart';
import 'package:admin_analytics/src/features/funnel/presentation/screens/admin_funnel_screen.dart';
import 'package:admin_analytics/src/features/metrics/presentation/screens/admin_metrics_screen.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/screens/admin_user_counts_screen.dart';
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

/// The metrics section, under the path segment of `AdminSection.metrics`: the
/// section's host route with its screens below it. `apps/admin_app` adds it to
/// `AdminAppRouter.sectionRoutes`, which gives the shell its children and tabs;
/// the shell's role gate covers it (Support does not see the section).
final List<AutoRoute> adminAnalyticsRoutes = [
  AutoRoute(
    page: adminAnalyticsShellRoute.page,
    path: AdminSection.metrics.segment,
    children: [
      AdminSectionScreenRoute(
        page: AdminMetricsRoute.page,
        path: AdminAnalyticsNavigationPaths.metricsSegment,
        initial: true,
      ),
      AdminSectionScreenRoute(
        page: AdminFunnelRoute.page,
        path: AdminAnalyticsNavigationPaths.funnelSegment,
      ),
      AdminSectionScreenRoute(
        page: AdminUserCountsRoute.page,
        path: AdminAnalyticsPaths.userCountsSegment,
      ),
    ],
  ),
];
