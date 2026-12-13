import 'package:admin_analytics/src/common/data/datasources/analytics_category_remote_data_source.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../support/analytics_ui.dart';

class _CountingSource implements AnalyticsCategoryRemoteDataSource {
  int calls = 0;

  @override
  Future<List<AnalyticsCategory>> list() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return const [];
  }
}

void main() {
  testWidgets('opening the funnel reads the categories once', (tester) async {
    final source = _CountingSource();
    await openAnalytics(
      tester,
      role: AdminStaffRole.admin,
      path: funnelPath,
      prepare: (_) async {
        await sl.unregister<AnalyticsCategoryRemoteDataSource>();
        sl.registerSingleton<AnalyticsCategoryRemoteDataSource>(source);
      },
    );

    expect(source.calls, 1);
  });
}
