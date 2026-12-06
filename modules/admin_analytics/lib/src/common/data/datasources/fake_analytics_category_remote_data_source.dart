import 'package:admin_analytics/src/common/data/datasources/analytics_category_remote_data_source.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_api/admin_api.dart' show AdminBackend;
import 'package:injectable/injectable.dart';

/// The seeded categories the fake servers also use.
@LazySingleton(
  as: AnalyticsCategoryRemoteDataSource,
  env: [AdminBackend.fakeEnvironment],
)
class FakeAnalyticsCategoryRemoteDataSource
    implements AnalyticsCategoryRemoteDataSource {
  const FakeAnalyticsCategoryRemoteDataSource();

  /// The categories of the seed, shared with the fake servers.
  static const seededCategories = [
    AnalyticsCategory(
      id: '00000000-0000-4000-8000-000000000101',
      name: 'Sport',
    ),
    AnalyticsCategory(
      id: '00000000-0000-4000-8000-000000000102',
      name: 'Games',
    ),
    AnalyticsCategory(id: '00000000-0000-4000-8000-000000000103', name: 'Food'),
    AnalyticsCategory(
      id: '00000000-0000-4000-8000-000000000104',
      name: 'Music',
    ),
    AnalyticsCategory(
      id: '00000000-0000-4000-8000-000000000105',
      name: 'Walks',
    ),
  ];

  @override
  Future<List<AnalyticsCategory>> list() async => seededCategories;
}
