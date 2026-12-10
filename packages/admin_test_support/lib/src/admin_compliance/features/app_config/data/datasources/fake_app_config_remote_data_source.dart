// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/app_config/data/datasources/app_config_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the app version and map configuration operations
/// until the app_configs backend serves them. It plays the server: every role
/// reads, only super admin and admin write (`FORBIDDEN` otherwise), a minimum
/// above the latest is `APP_CONFIG_VERSION_ORDER_INVALID`, a tile template
/// without `{z}`, `{x}` and `{y}` or with a user placeholder is
/// `APP_CONFIG_TILE_URL_INVALID` and an attribution without
/// «© OpenStreetMap contributors» is `APP_CONFIG_ATTRIBUTION_REQUIRED`
/// (BRQ-01 S9, R15; BRQ-14 S3 step 4, R7).
class FakeAppConfigRemoteDataSource implements AppConfigRemoteDataSource {
  FakeAppConfigRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeAppConfigRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) {
    final now = _now().toUtc();
    _versions.addAll({
      ClientPlatform.ios: _Version(
        '1.4.0',
        '1.2.0',
        'https://apps.example/ios',
      ),
      ClientPlatform.android: _Version('1.4.0', '1.3.0', null),
      ClientPlatform.web: _Version('1.4.0', '1.0.0', null),
    });
    _updatedAt = now.subtract(const Duration(days: 3));
    _map = AdminAppMapConfig(
      tileUrlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      attributionText: '© OpenStreetMap contributors',
      attributionUrl: 'https://www.openstreetmap.org/copyright',
      minZoom: 3,
      maxZoom: 19,
      defaultCenter: const GeoPoint(lat: 43.238949, lng: 76.889709),
      updatedAt: _updatedAt,
    );
  }

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/app-config';

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listVersionsOp = 'compliance.app_config.listVersions';
  static const updateVersionOp = 'compliance.app_config.updateVersion';
  static const getMapConfigOp = 'compliance.app_config.getMapConfig';
  static const updateMapConfigOp = 'compliance.app_config.updateMapConfig';

  final Map<ClientPlatform, _Version> _versions = {};
  late DateTime _updatedAt;
  late AdminAppMapConfig _map;

  void _guard(String method, String path, {required bool write}) {
    final staff = _session.currentStaff;
    if (staff == null) _fail(method, path, 401, 'UNAUTHORIZED');
    if (write &&
        staff.role != AdminStaffRole.superAdmin &&
        staff.role != AdminStaffRole.admin) {
      _fail(method, path, 403, 'FORBIDDEN');
    }
  }

  Never _fail(String method, String path, int status, String code) =>
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  static List<int> _parts(String version) =>
      version.split('.').map(int.parse).toList();

  static bool _above(String a, String b) {
    final left = _parts(a);
    final right = _parts(b);
    for (var i = 0; i < 3; i++) {
      if (left[i] != right[i]) return left[i] > right[i];
    }
    return false;
  }

  AdminAppVersion _view(ClientPlatform platform) {
    final version = _versions[platform] ?? _Version('0.0.0', '0.0.0', null);
    return AdminAppVersion(
      platform: platform,
      latestVersion: AdminAppSemver(version.latest),
      minimumVersion: AdminAppSemver(version.minimum),
      storeUrl: version.storeUrl,
      updatedAt: version.updatedAt ?? _updatedAt,
    );
  }

  @override
  Future<AdminAppVersionPageResponse> listVersions() async {
    await FakeCallControl.instance.enter(listVersionsOp);
    await _wait();
    _guard('GET', '$_path/versions', write: false);
    return AdminAppVersionPageResponse(
      items: [for (final platform in ClientPlatform.values) _view(platform)],
      pagination: PaginationMeta(
        page: 1,
        limit: 100,
        totalItems: ClientPlatform.values.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  @override
  Future<AdminAppVersion> updateVersion(
    ClientPlatform platform,
    AdminAppVersionUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateVersionOp);
    await _wait();
    final path = '$_path/versions/${platform.value}';
    _guard('PUT', path, write: true);
    if (_above(body.minimumVersion.value, body.latestVersion.value)) {
      _fail('PUT', path, 422, 'APP_CONFIG_VERSION_ORDER_INVALID');
    }
    _versions[platform] = _Version(
      body.latestVersion.value,
      body.minimumVersion.value,
      body.storeUrl,
      updatedAt: _now().toUtc(),
    );
    return _view(platform);
  }

  @override
  Future<AdminAppMapConfig> getMapConfig() async {
    await FakeCallControl.instance.enter(getMapConfigOp);
    await _wait();
    _guard('GET', '$_path/map', write: false);
    return _map;
  }

  @override
  Future<AdminAppMapConfig> updateMapConfig(
    AdminAppMapConfigUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateMapConfigOp);
    await _wait();
    const path = '$_path/map';
    _guard('PUT', path, write: true);
    final template = body.tileUrlTemplate;
    final names = {
      for (final match in RegExp(r'\{([^{}]*)\}').allMatches(template))
        match.group(1) ?? '',
    };
    if (!names.containsAll(const {'z', 'x', 'y'}) ||
        names.any((name) => !const {'z', 'x', 'y', 's', 'r'}.contains(name))) {
      _fail('PUT', path, 422, 'APP_CONFIG_TILE_URL_INVALID');
    }
    if (!body.attributionText.contains('© OpenStreetMap contributors')) {
      _fail('PUT', path, 422, 'APP_CONFIG_ATTRIBUTION_REQUIRED');
    }
    return _map = AdminAppMapConfig(
      tileUrlTemplate: template,
      attributionText: body.attributionText,
      attributionUrl: body.attributionUrl,
      minZoom: body.minZoom,
      maxZoom: body.maxZoom,
      defaultCenter: body.defaultCenter,
      updatedAt: _now().toUtc(),
    );
  }
}

class _Version {
  _Version(this.latest, this.minimum, this.storeUrl, {this.updatedAt});

  final String latest;
  final String minimum;
  final String? storeUrl;
  final DateTime? updatedAt;
}
