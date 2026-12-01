import 'package:admin_analytics/admin_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the users from Kazakhstan open at their own path', () {
    final registry = AdminRouteRegistry();
    final opened = <String>[];

    registerAdminAnalyticsRoutes(registry, opened.add);

    expect(registry.canOpen(const AdminKzUserCountRouteContract()), isTrue);
    registry.open(const AdminKzUserCountRouteContract());
    expect(opened, ['/home/metrics/users']);
  });

  test('the screens are below the metrics section of the shell', () {
    expect(
      AdminAnalyticsPaths.metrics,
      '/home/${AdminSection.metrics.segment}',
    );
    expect(AdminAnalyticsPaths.funnel, '${AdminAnalyticsPaths.metrics}/funnel');
    expect(
      AdminAnalyticsPaths.userCounts,
      '${AdminAnalyticsPaths.metrics}/users',
    );
  });
}
