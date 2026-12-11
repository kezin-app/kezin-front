import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The `admin_app_configs_*` operations of the app versions:
/// answers with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class AppConfigRemoteDataSource {
  Future<AdminAppVersionPageResponse> listVersions();

  Future<AdminAppVersion> updateVersion(
    ClientPlatform platform,
    AdminAppVersionUpdateRequest body,
  );
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: AppConfigRemoteDataSource)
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
}
