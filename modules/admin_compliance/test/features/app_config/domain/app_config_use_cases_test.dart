import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/get_map_config_use_case.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/list_app_versions_use_case.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_app_version_use_case.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_map_config_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/app_config_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements AppConfigRepository {}

void main() {
  late _MockRepository repository;
  late MockSession session;

  setUpAll(() {
    registerFallbackValue(
      const AppVersionEdit(
        platform: AppPlatform.ios,
        latestVersion: '1.0.0',
        minimumVersion: '1.0.0',
      ),
    );
    registerFallbackValue(mapConfig);
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(() => repository.listVersions())
        .thenAnswer((_) async => Right(appVersions().items));
    when(() => repository.getMapConfig())
        .thenAnswer((_) async => const Right(mapConfig));
    when(() => repository.updateVersion(any()))
        .thenAnswer((_) async => Right(appConfig()));
    when(() => repository.updateMapConfig(any()))
        .thenAnswer((_) async => const Right(mapConfig));
  });

  String? code(Either<Failure, Object?> result) =>
      (result.swap().toOption().toNullable() as AdminApiFailure?)?.errorCode;

  group('reading', () {
    test('every role reads; only admin and super admin may write', () async {
      for (final role in AdminStaffRole.values) {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        final writes =
            role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin;
        final versions = await ListAppVersionsUseCase(repository, session)(
          const NoParams(),
        );
        expect(versions.toOption().toNullable()?.canWrite, writes);
        final map = await GetMapConfigUseCase(repository, session)(
          const NoParams(),
        );
        expect(map.toOption().toNullable()?.canWrite, writes);
      }
    });

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await ListAppVersionsUseCase(repository, session)(
        const NoParams(),
      );
      expect(result.swap().toOption().toNullable(), isA<UnauthorizedFailure>());
    });
  });

  group('UpdateAppVersionUseCase', () {
    UpdateAppVersionUseCase useCase() =>
        UpdateAppVersionUseCase(repository, session);

    AppVersionEdit edit({
      String latest = '1.4.0',
      String minimum = '1.2.0',
      String? store,
    }) => AppVersionEdit(
      platform: AppPlatform.android,
      latestVersion: latest,
      minimumVersion: minimum,
      storeUrl: store,
    );

    test('a minimum above the latest is refused as the server would', () async {
      expect(
        code(await useCase()(edit(minimum: '1.5.0'))),
        'APP_CONFIG_VERSION_ORDER_INVALID',
      );
      expect(
        code(await useCase()(edit(minimum: '2.0.0'))),
        'APP_CONFIG_VERSION_ORDER_INVALID',
      );
      verifyNever(() => repository.updateVersion(any()));
    });

    test('equal and lower minimums are accepted, compared by number', () async {
      expect((await useCase()(edit(minimum: '1.4.0'))).isRight(), isTrue);
      expect(
        (await useCase()(edit(latest: '1.10.0', minimum: '1.9.0'))).isRight(),
        isTrue,
      );
    });

    test('a version that is not three numbers is a validation error', () async {
      for (final bad in ['1.4', '1.4.0.1', 'a.b.c', '']) {
        expect(
          code(await useCase()(edit(latest: bad))),
          'VALIDATION_ERROR',
          reason: bad,
        );
      }
    });

    test('a store address must be a web address', () async {
      expect(
        code(await useCase()(edit(store: 'not a url'))),
        'VALIDATION_ERROR',
      );
      expect(
        code(await useCase()(edit(store: 'ftp://x.test/a'))),
        'VALIDATION_ERROR',
      );
      await useCase()(edit(store: '  '));
      final saved =
          verify(() => repository.updateVersion(captureAny())).captured.single
              as AppVersionEdit;
      expect(saved.storeUrl, isNull);
    });

    test('moderator and support make no request', () async {
      for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        expect(code(await useCase()(edit())), 'FORBIDDEN');
      }
      verifyNever(() => repository.updateVersion(any()));
    });
  });

  group('UpdateMapConfigUseCase', () {
    UpdateMapConfigUseCase useCase() =>
        UpdateMapConfigUseCase(repository, session);

    MapConfig config({
      String template = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      String attribution = '© OpenStreetMap contributors',
      int minZoom = 3,
      int maxZoom = 19,
      double lat = 43.2,
      double lng = 76.9,
      String attributionUrl = 'https://www.openstreetmap.org/copyright',
    }) => MapConfig(
      tileUrlTemplate: template,
      attributionText: attribution,
      attributionUrl: attributionUrl,
      minZoom: minZoom,
      maxZoom: maxZoom,
      centerLat: lat,
      centerLng: lng,
    );

    test('a valid configuration goes to the server', () async {
      expect((await useCase()(config())).isRight(), isTrue);
      expect(
        (await useCase()(
          config(
            template: 'https://{s}.tile.example.org/{z}/{x}/{y}{r}.png',
            attribution: 'Tiles © OpenStreetMap contributors',
          ),
        )).isRight(),
        isTrue,
      );
    });

    test('a template without z, x or y is refused', () async {
      for (final template in [
        'https://tile.example.org/{z}/{x}.png',
        'https://tile.example.org/{x}/{y}.png',
        'https://tile.example.org/tiles.png',
        '',
      ]) {
        expect(
          code(await useCase()(config(template: template))),
          'APP_CONFIG_TILE_URL_INVALID',
          reason: template,
        );
      }
    });

    test('a template with a user identifier placeholder is refused', () async {
      for (final template in [
        'https://tile.example.org/{z}/{x}/{y}.png?u={user_id}',
        'https://tile.example.org/{z}/{x}/{y}.png?uid={uid}',
        'https://tile.example.org/{z}/{x}/{y}.png?x={}',
      ]) {
        expect(
          code(await useCase()(config(template: template))),
          'APP_CONFIG_TILE_URL_INVALID',
          reason: template,
        );
      }
    });

    test('a template that is not a web address is refused', () async {
      expect(
        code(await useCase()(config(template: '{z}/{x}/{y}'))),
        'APP_CONFIG_TILE_URL_INVALID',
      );
    });

    test('an attribution without the OSM credit is refused', () async {
      for (final attribution in ['Map tiles', '© openstreetmap contributors']) {
        expect(
          code(await useCase()(config(attribution: attribution))),
          'APP_CONFIG_ATTRIBUTION_REQUIRED',
        );
      }
    });

    test('numbers and the link are checked first', () async {
      for (final bad in [
        config(minZoom: -1),
        config(maxZoom: 23),
        config(minZoom: 10, maxZoom: 5),
        config(lat: 91),
        config(lng: -181),
        config(attributionUrl: 'osm'),
      ]) {
        expect(code(await useCase()(bad)), 'VALIDATION_ERROR');
      }
      verifyNever(() => repository.updateMapConfig(any()));
    });

    test('moderator and support make no request', () async {
      for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        expect(code(await useCase()(config())), 'FORBIDDEN');
      }
      verifyNever(() => repository.updateMapConfig(any()));
    });
  });
}
