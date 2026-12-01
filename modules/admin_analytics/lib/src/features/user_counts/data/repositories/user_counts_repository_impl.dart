import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/data/datasources/user_counts_remote_data_source.dart';
import 'package:admin_analytics/src/features/user_counts/data/mappers/user_counts_mapper.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart';
import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UserCountsRepository)
class UserCountsRepositoryImpl implements UserCountsRepository {
  UserCountsRepositoryImpl(this._remoteDataSource);

  final UserCountsRemoteDataSource _remoteDataSource;

  @override
  FutureEither<KzUserCountSummary> getSummary() async {
    final source = '$runtimeType.getSummary';
    try {
      final response = await _remoteDataSource.getSummary();
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<KzDailyCountPage> listDailyCounts({
    required AnalyticsPeriod period,
    required int page,
  }) async {
    final source = '$runtimeType.listDailyCounts';
    try {
      final response = await _remoteDataSource.listDailyCounts(
        from: period.fromParam,
        to: period.toParam,
        pageNumber: page,
        limit: UserCountsRules.pageSize,
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<String> exportCsv(AnalyticsPeriod period) async {
    final source = '$runtimeType.exportCsv';
    try {
      final csv = await _remoteDataSource.exportCsv(
        from: period.fromParam,
        to: period.toParam,
      );
      return Right(csv);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
