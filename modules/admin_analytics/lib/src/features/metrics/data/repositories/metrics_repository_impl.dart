import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/metrics/data/datasources/metrics_remote_data_source.dart';
import 'package:admin_analytics/src/features/metrics/data/mappers/metrics_mapper.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MetricsRepository)
class MetricsRepositoryImpl implements MetricsRepository {
  MetricsRepositoryImpl(this._remoteDataSource);

  final MetricsRemoteDataSource _remoteDataSource;

  @override
  FutureEither<WeeklyMetricsPage> listWeekly(AnalyticsPeriod period) async {
    final source = '$runtimeType.listWeekly';
    try {
      final response = await _remoteDataSource.listWeekly(
        from: period.fromParam,
        to: period.toParam,
        limit: MetricsRules.weeksLimit,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<EventMetricsPage> listEvents({
    required AnalyticsPeriod period,
    required MetricsFilters filters,
    required int page,
  }) async {
    final source = '$runtimeType.listEvents';
    try {
      final response = await _remoteDataSource.listEvents(
        from: period.fromParam,
        to: period.toParam,
        pageNumber: page,
        limit: MetricsRules.eventsPageSize,
        eventType: filters.eventType?.toApi(),
        categoryId: filters.categoryId,
        recordingStatus: filters.recordingStatus?.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<String> exportCsv(MetricsExportRequest request) async {
    final source = '$runtimeType.exportCsv';
    try {
      final csv = await _remoteDataSource.exportCsv(
        block: request.block.toApi(),
        from: request.from,
        to: request.to,
        eventType: request.filters.eventType?.toApi(),
        categoryId: request.filters.categoryId,
      );
      return Right(csv);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
