import 'package:shared/shared.dart';

/// Pages of the users section that only this module opens. The profile that
/// other modules open is in `AdminUsersPaths` of `shared`.
abstract final class AdminUsersNavigationPaths {
  /// The segments below the section's own, in its router.
  static const String searchSegment = '';
  static const String staffSegment = 'staff';
  static const String deletionsSegment = 'deletions';
  static const String dataRequestsSegment = 'profile/:userId/data-requests';

  /// The absolute paths below `/home`.
  static const String search = '/home/users';
  static const String staff = '/home/users/$staffSegment';
  static const String deletions = '/home/users/$deletionsSegment';
  static const String dataRequestsPage = '/home/users/$dataRequestsSegment';

  static String dataRequestsOf(String userId) =>
      buildClientPath(dataRequestsPage, params: {'userId': userId});
}
