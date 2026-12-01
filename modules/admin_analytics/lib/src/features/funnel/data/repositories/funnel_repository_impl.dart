import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/funnel/data/datasources/funnel_remote_data_source.dart';
import 'package:admin_analytics/src/features/funnel/data/mappers/funnel_mapper.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/repositories/funnel_repository.dart';
import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FunnelRepository)
class FunnelRepositoryImpl implements FunnelRepository {
  FunnelRepositoryImpl(this._remoteDataSource);

  final FunnelRemoteDataSource _remoteDataSource;

  @override
  FutureEither<({FunnelSteps totals, List<FunnelDay> days})> getFunnel({
    required AnalyticsPeriod period,
    required FunnelFilters filters,
  }) async {
    final source = '$runtimeType.getFunnel';
    try {
      final response = await _remoteDataSource.getFunnel(
        from: period.fromParam,
        to: period.toParam,
        platform: filters.platform?.toApi(),
        categoryId: filters.categoryId,
        eventType: filters.eventType?.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<CounterPage> listCounters({
    required AnalyticsPeriod period,
    required CounterFilters filters,
    required CounterSortKey sortKey,
    required bool ascending,
    required int page,
  }) async {
    final source = '$runtimeType.listCounters';
    try {
      final response = await _remoteDataSource.listCounters(
        from: period.fromParam,
        to: period.toParam,
        pageNumber: page,
        limit: FunnelRules.countersPageSize,
        sortKey: switch (sortKey) {
          CounterSortKey.day => 'day',
          CounterSortKey.count => 'count',
        },
        sortingMethod: ascending
            ? AdminUsersListAccountDeletionsSortingMethod.asc
            : AdminUsersListAccountDeletionsSortingMethod.desc,
        name: filters.name?.toApi(),
        platform: filters.platform?.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
