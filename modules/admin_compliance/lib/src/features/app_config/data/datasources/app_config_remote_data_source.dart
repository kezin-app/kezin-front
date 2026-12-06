import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The `admin_app_configs_*` operations of the app versions and the map:
/// answers with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class AppConfigRemoteDataSource {
  Future<AdminAppVersionPageResponse> listVersions();

  Future<AdminAppVersion> updateVersion(
    ClientPlatform platform,
    AdminAppVersionUpdateRequest body,
  );

  Future<AdminAppMapConfig> getMapConfig();

  Future<AdminAppMapConfig> updateMapConfig(
    AdminAppMapConfigUpdateRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AppConfigRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AppConfigRemoteDataSourceImpl implements AppConfigRemoteDataSource {
  AppConfigRemoteDataSourceImpl(this._api);

  /// There is one version per platform; one page holds them all.
  static const _limit = 100;

  final AdminApi _api;

  @override
  Future<AdminAppVersionPageResponse> listVersions() =>
      _api.adminAppConfigs.adminAppConfigsListVersions(limit: _limit);

  @override
  Future<AdminAppVersion> updateVersion(
    ClientPlatform platform,
    AdminAppVersionUpdateRequest body,
  ) => _api.adminAppConfigs.adminAppConfigsUpdateVersion(
    platform: platform,
    body: body,
  );

  @override
  Future<AdminAppMapConfig> getMapConfig() =>
      _api.adminAppConfigs.adminAppConfigsGetMapConfig();

  @override
  Future<AdminAppMapConfig> updateMapConfig(
    AdminAppMapConfigUpdateRequest body,
  ) => _api.adminAppConfigs.adminAppConfigsUpdateMapConfig(body: body);
}
