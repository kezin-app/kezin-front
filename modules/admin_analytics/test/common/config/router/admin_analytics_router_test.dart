import 'package:admin_analytics/src/common/config/constants/admin_analytics_navigation_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the screens are below the metrics section of the shell', () {
    expect(
      AdminAnalyticsNavigationPaths.metrics,
      '/home/${AdminSection.metrics.segment}',
    );
    expect(
      AdminAnalyticsNavigationPaths.funnel,
      '${AdminAnalyticsNavigationPaths.metrics}/funnel',
    );
    expect(
      AdminAnalyticsPaths.userCounts,
      '${AdminAnalyticsNavigationPaths.metrics}/users',
    );
  });
}
