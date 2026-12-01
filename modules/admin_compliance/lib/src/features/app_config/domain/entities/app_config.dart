import 'package:equatable/equatable.dart';

/// The client platforms with an app version (`ClientPlatform`).
enum AppPlatform {
  ios('ios'),
  android('android'),
  web('web');

  const AppPlatform(this.value);

  final String value;
}

/// The latest and minimum app version of a platform (BRQ-01 S9, R15). An app
/// older than [minimumVersion] must update before it does anything else.
final class AppConfig extends Equatable {
  const AppConfig({
    required this.platform,
    required this.latestVersion,
    required this.minimumVersion,
    required this.updatedAt,
    this.storeUrl,
  });

  final AppPlatform platform;

  /// `major.minor.patch`.
  final String latestVersion;

  /// `major.minor.patch`; never above [latestVersion].
  final String minimumVersion;

  /// Where the update is found; null when not set.
  final String? storeUrl;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    platform,
    latestVersion,
    minimumVersion,
    storeUrl,
    updatedAt,
  ];
}

/// The versions of every platform, and whether the role may change them.
final class AppVersionList extends Equatable {
  const AppVersionList({required this.items, this.canWrite = false});

  final List<AppConfig> items;

  /// Whether the signed-in role changes the configuration (super admin and
  /// admin). Set by the use case; the server stays the authority.
  final bool canWrite;

  @override
  List<Object?> get props => [items, canWrite];
}

/// The versions of one platform as typed.
final class AppVersionEdit extends Equatable {
  const AppVersionEdit({
    required this.platform,
    required this.latestVersion,
    required this.minimumVersion,
    this.storeUrl,
  });

  final AppPlatform platform;
  final String latestVersion;
  final String minimumVersion;
  final String? storeUrl;

  @override
  List<Object?> get props => [
    platform,
    latestVersion,
    minimumVersion,
    storeUrl,
  ];
}

/// The OpenStreetMap tile configuration (BRQ-14 S3 step 4, R7). Requests to
/// the tile provider carry only tiles and the places shown, never a user
/// identifier.
final class MapConfig extends Equatable {
  const MapConfig({
    required this.tileUrlTemplate,
    required this.attributionText,
    required this.attributionUrl,
    required this.minZoom,
    required this.maxZoom,
    required this.centerLat,
    required this.centerLng,
    this.updatedAt,
  });

  /// With `{z}`, `{x}` and `{y}`.
  final String tileUrlTemplate;

  /// Contains «© OpenStreetMap contributors».
  final String attributionText;
  final String attributionUrl;
  final int minZoom;
  final int maxZoom;

  /// The default centre of the map.
  final double centerLat;
  final double centerLng;

  /// When the server saved it; null for what was just typed.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    tileUrlTemplate,
    attributionText,
    attributionUrl,
    minZoom,
    maxZoom,
    centerLat,
    centerLng,
    updatedAt,
  ];
}

/// The map configuration and whether the role may change it.
final class MapConfigView extends Equatable {
  const MapConfigView({required this.config, this.canWrite = false});

  final MapConfig config;
  final bool canWrite;

  @override
  List<Object?> get props => [config, canWrite];
}

/// The rules of the app configuration forms (BRQ-01 R15; BRQ-14 R7).
abstract final class AppConfigRules {
  /// What the attribution must say (BRQ-14 S3 step 4; OSM licence).
  static const requiredAttribution = '© OpenStreetMap contributors';
  static const tileUrlMaxLength = 500;
  static const attributionMaxLength = 200;
  static const urlMaxLength = 500;
  static const zoomMin = 0;
  static const zoomMax = 22;

  /// `major.minor.patch`.
  static final semverPattern = RegExp(r'^\d+\.\d+\.\d+$');

  /// The placeholders a tile template may use: the tile coordinates, the
  /// subdomain and the retina suffix. Any other placeholder could carry a
  /// user identifier (BRQ-14 R7) and is refused.
  static const allowedPlaceholders = {'z', 'x', 'y', 's', 'r'};

  /// Compares two `major.minor.patch` versions.
  static int compareVersions(String a, String b) {
    final left = a.split('.').map(int.parse).toList();
    final right = b.split('.').map(int.parse).toList();
    for (var i = 0; i < 3; i++) {
      if (left[i] != right[i]) return left[i].compareTo(right[i]);
    }
    return 0;
  }

  /// Whether [value] is an absolute http(s) address.
  static bool isHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'https' || uri.scheme == 'http');
  }
}
