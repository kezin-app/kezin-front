import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_api/admin_api.dart' show AdminBackend, adminApiDioName;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The event categories of the metrics filters. No `/v1/admin` operation lists
/// the catalog, so the real source reads the public `/v1/catalogs/categories`
/// (decision of 2026-12-06 in `admin-autonomous-decisions.md`). Throws what
/// Dio throws.
abstract class AnalyticsCategoryRemoteDataSource {
  Future<List<AnalyticsCategory>> list();
}

/// Reads `/v1/catalogs/categories` on the admin Dio. Registered for
/// `AdminBackend.realEnvironment`.
@LazySingleton(
  as: AnalyticsCategoryRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AnalyticsCategoryRemoteDataSourceImpl
    implements AnalyticsCategoryRemoteDataSource {
  AnalyticsCategoryRemoteDataSourceImpl(@Named(adminApiDioName) this._dio);

  /// One page of the maximum size holds the whole catalog.
  static const _limit = 100;

  final Dio _dio;

  @override
  Future<List<AnalyticsCategory>> list() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/catalogs/categories',
      queryParameters: {
        'limit': _limit,
        'sort_key': 'position',
        'sorting_method': 'asc',
      },
    );
    final items = response.data?['items'] as List<dynamic>? ?? const [];
    return [
      for (final item in items.cast<Map<String, dynamic>>())
        AnalyticsCategory(
          id: item['id'] as String,
          name: item['name'] as String,
        ),
    ];
  }
}
