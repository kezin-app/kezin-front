import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';

import 'log_fixtures.dart';

AppConfig appConfig({
  AppPlatform platform = AppPlatform.ios,
  String latest = '1.4.0',
  String minimum = '1.2.0',
  String? storeUrl = 'https://apps.example/ios',
}) => AppConfig(
  platform: platform,
  latestVersion: latest,
  minimumVersion: minimum,
  storeUrl: storeUrl,
  updatedAt: fixtureNow,
);

AppVersionList appVersions({bool canWrite = true}) => AppVersionList(
  items: [
    appConfig(),
    appConfig(
      platform: AppPlatform.android,
      minimum: '1.3.0',
      storeUrl: null,
    ),
    appConfig(platform: AppPlatform.web, minimum: '1.0.0', storeUrl: null),
  ],
  canWrite: canWrite,
);
