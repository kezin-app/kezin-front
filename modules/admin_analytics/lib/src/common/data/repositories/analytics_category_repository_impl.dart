import 'package:admin_analytics/src/common/data/datasources/analytics_category_remote_data_source.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/repositories/analytics_category_repository.dart';
import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AnalyticsCategoryRepository)
class AnalyticsCategoryRepositoryImpl implements AnalyticsCategoryRepository {
  AnalyticsCategoryRepositoryImpl(this._remoteDataSource);

  final AnalyticsCategoryRemoteDataSource _remoteDataSource;

  @override
  FutureEither<List<AnalyticsCategory>> list() async {
    final source = '$runtimeType.list';
    try {
      return Right(await _remoteDataSource.list());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
