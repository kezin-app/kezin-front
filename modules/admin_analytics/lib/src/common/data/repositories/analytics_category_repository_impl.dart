import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/repositories/analytics_category_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The categories of the metrics filters. No `/v1/admin` operation lists the
/// catalog yet, so this serves the seeded categories the fake servers use
/// (open question for the architect, `deferred-work.md`); when an operation
/// exists, read it here and drop the seed.
@LazySingleton(as: AnalyticsCategoryRepository)
class AnalyticsCategoryRepositoryImpl implements AnalyticsCategoryRepository {
  const AnalyticsCategoryRepositoryImpl();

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
  FutureEither<List<AnalyticsCategory>> list() async =>
      const Right(seededCategories);
}
