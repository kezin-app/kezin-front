import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/features/app_config/data/datasources/fake_app_config_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late FakeAppConfigRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeAppConfigRemoteDataSource.withClock(
      () => fixtureNow,
      session,
    );
  });

  Matcher failsWith(int status, String code) => throwsA(
    isA<DioException>()
        .having((e) => e.response?.statusCode, 'status', status)
        .having(
          (e) =>
              ((e.response?.data as Map<String, Object?>?)?['details']
                  as Map<String, Object?>?)?['error_code'],
          'code',
          code,
        ),
  );

  AdminAppMapConfigUpdateRequest map({
    String template = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    String attribution = '© OpenStreetMap contributors',
  }) => AdminAppMapConfigUpdateRequest(
    tileUrlTemplate: template,
    attributionText: attribution,
    attributionUrl: 'https://www.openstreetmap.org/copyright',
    minZoom: 2,
    maxZoom: 18,
    defaultCenter: const GeoPoint(lat: 51.1, lng: 71.4),
  );

  test('lists a version per platform', () async {
    final page = await source.listVersions();
    expect(page.items.map((v) => v.platform), ClientPlatform.values);
    expect(page.items.first.minimumVersion.value, '1.2.0');
  });

  test('saves versions and refuses a minimum above the latest', () async {
    final saved = await source.updateVersion(
      ClientPlatform.android,
      const AdminAppVersionUpdateRequest(
        latestVersion: AdminAppSemver('2.0.0'),
        minimumVersion: AdminAppSemver('1.9.0'),
        storeUrl: null,
      ),
    );
    expect(saved.minimumVersion.value, '1.9.0');
    final again = await source.listVersions();
    expect(
      again.items
          .firstWhere((v) => v.platform == ClientPlatform.android)
          .latestVersion
          .value,
      '2.0.0',
    );
    await expectLater(
      source.updateVersion(
        ClientPlatform.web,
        const AdminAppVersionUpdateRequest(
          latestVersion: AdminAppSemver('1.0.0'),
          minimumVersion: AdminAppSemver('1.1.0'),
          storeUrl: null,
        ),
      ),
      failsWith(422, 'APP_CONFIG_VERSION_ORDER_INVALID'),
    );
  });

  test('the map configuration keeps the OSM rules', () async {
    final saved = await source.updateMapConfig(map());
    expect(saved.maxZoom, 18);
    expect((await source.getMapConfig()).defaultCenter.lat, 51.1);
    await expectLater(
      source.updateMapConfig(map(template: 'https://t.test/{z}/{x}.png')),
      failsWith(422, 'APP_CONFIG_TILE_URL_INVALID'),
    );
    await expectLater(
      source.updateMapConfig(
        map(template: 'https://t.test/{z}/{x}/{y}.png?u={user_id}'),
      ),
      failsWith(422, 'APP_CONFIG_TILE_URL_INVALID'),
    );
    await expectLater(
      source.updateMapConfig(map(attribution: 'Tiles')),
      failsWith(422, 'APP_CONFIG_ATTRIBUTION_REQUIRED'),
    );
  });

  test('moderator and support read but are 403 on writes', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect((await source.listVersions()).items, isNotEmpty);
      expect(await source.getMapConfig(), isNotNull);
      await expectLater(
        source.updateMapConfig(map()),
        failsWith(403, 'FORBIDDEN'),
      );
    }
  });
}
