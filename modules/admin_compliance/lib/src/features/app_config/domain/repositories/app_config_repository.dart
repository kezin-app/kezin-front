import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:core/core.dart';

abstract interface class AppConfigRepository {
  /// `admin_app_configs_list_versions`.
  FutureEither<List<AppConfig>> listVersions();

  /// `admin_app_configs_update_version`.
  FutureEither<AppConfig> updateVersion(AppVersionEdit edit);

  /// `admin_app_configs_get_map_config`.
  FutureEither<MapConfig> getMapConfig();

  /// `admin_app_configs_update_map_config`.
  FutureEither<MapConfig> updateMapConfig(MapConfig config);
}
