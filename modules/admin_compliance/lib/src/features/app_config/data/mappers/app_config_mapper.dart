import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';

extension AppPlatformApiX on AppPlatform {
  api.ClientPlatform toApi() => api.ClientPlatform.fromJson(value);
}

extension AppVersionMapper on api.AdminAppVersion {
  AppConfig toEntity() => AppConfig(
    platform: AppPlatform.values.firstWhere(
      (item) => item.value == platform.value,
    ),
    latestVersion: latestVersion.value,
    minimumVersion: minimumVersion.value,
    storeUrl: storeUrl,
    updatedAt: updatedAt,
  );
}
