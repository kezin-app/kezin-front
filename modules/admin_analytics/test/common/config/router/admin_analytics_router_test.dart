import 'package:admin_analytics/admin_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the metrics screen is the metrics section of the shell', () {
    expect(
      AdminAnalyticsPaths.metrics,
      '/home/${AdminSection.metrics.segment}',
    );
  });
}
