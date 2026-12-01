import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/app_config/data/datasources/app_config_remote_data_source.dart';
import 'package:admin_compliance/src/features/app_config/data/mappers/app_config_mapper.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppConfigRepository)
class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl(this._remoteDataSource);

  final AppConfigRemoteDataSource _remoteDataSource;

  /// Runs [call] and returns what it answers, or the failure it throws.
  FutureEither<T> _run<T>(String operation, Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Object catch (error) {
      return Left(
        error.toAdminApiFailure(source: '$runtimeType.$operation'),
      );
    }
  }

  @override
  FutureEither<List<AppConfig>> listVersions() =>
      _run('listVersions', () async {
        final page = await _remoteDataSource.listVersions();
        return [for (final item in page.items) item.toEntity()];
      });

  @override
  FutureEither<AppConfig> updateVersion(AppVersionEdit edit) =>
      _run('updateVersion', () async {
        final response = await _remoteDataSource.updateVersion(
          edit.platform.toApi(),
          api.AdminAppVersionUpdateRequest(
            latestVersion: api.AdminAppSemver(edit.latestVersion),
            minimumVersion: api.AdminAppSemver(edit.minimumVersion),
            storeUrl: edit.storeUrl,
          ),
        );
        return response.toEntity();
      });

  @override
  FutureEither<MapConfig> getMapConfig() => _run(
    'getMapConfig',
    () async => (await _remoteDataSource.getMapConfig()).toEntity(),
  );

  @override
  FutureEither<MapConfig> updateMapConfig(MapConfig config) => _run(
    'updateMapConfig',
    () async => (await _remoteDataSource.updateMapConfig(
      config.toRequest(),
    )).toEntity(),
  );
}
