import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/repositories/analytics_category_repository.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The categories the metrics and funnel filters offer.
@lazySingleton
class ListAnalyticsCategoriesUseCase
    extends UseCase<List<AnalyticsCategory>, NoParams> {
  ListAnalyticsCategoriesUseCase(this._repository, this._guard);

  final AnalyticsCategoryRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<List<AnalyticsCategory>> call(NoParams params) async {
    final access = _guard.check('$runtimeType.call');
    return access.fold(Left.new, (_) => _repository.list());
  }
}
