import 'package:client_auth/src/features/app_update/data/api/kezin_app_config_api.dart';
import 'package:injectable/injectable.dart';

/// The `app_configs_get_config` operation of the generated `/v1` client.
abstract interface class AppConfigRemoteDataSource {
  Future<AppConfigResponse> getConfig();
}

@Singleton(as: AppConfigRemoteDataSource)
class AppConfigRemoteDataSourceImpl implements AppConfigRemoteDataSource {
  AppConfigRemoteDataSourceImpl(this._api);

  final KezinAppConfigApi _api;

  @override
  Future<AppConfigResponse> getConfig() =>
      _api.appConfigs.appConfigsGetConfig();
}
