import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages the client app itself owns that other modules reach.
abstract final class ClientAppPaths {
  /// Root paths: the registration walls a guest meets (BRQ-01 S11).
  static const String profileWall = '/profile-wall/:userId';
  static const String requestWall = '/request-wall/:requestId';

  static String profileWallOf(String userId) =>
      buildClientPath(profileWall, params: {'userId': userId});

  static String requestWallOf(String requestId) =>
      buildClientPath(requestWall, params: {'requestId': requestId});
}
