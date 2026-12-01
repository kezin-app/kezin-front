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

extension MapConfigMapper on api.AdminAppMapConfig {
  MapConfig toEntity() => MapConfig(
    tileUrlTemplate: tileUrlTemplate,
    attributionText: attributionText,
    attributionUrl: attributionUrl,
    minZoom: minZoom,
    maxZoom: maxZoom,
    centerLat: defaultCenter.lat.toDouble(),
    centerLng: defaultCenter.lng.toDouble(),
    updatedAt: updatedAt,
  );
}

extension MapConfigApiX on MapConfig {
  api.AdminAppMapConfigUpdateRequest toRequest() =>
      api.AdminAppMapConfigUpdateRequest(
        tileUrlTemplate: tileUrlTemplate,
        attributionText: attributionText,
        attributionUrl: attributionUrl,
        minZoom: minZoom,
        maxZoom: maxZoom,
        defaultCenter: api.GeoPoint(lat: centerLat, lng: centerLng),
      );
}
