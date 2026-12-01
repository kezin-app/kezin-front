import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:core/core.dart';

abstract interface class AnalyticsCategoryRepository {
  /// The event categories a filter offers, in the interface language.
  FutureEither<List<AnalyticsCategory>> list();
}
