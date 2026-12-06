import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the profile module that other modules open (BRQ-02).
abstract final class ClientProfilePaths {
  /// A root path: a public profile; a guest meets the wall (Story 102.2).
  static const String publicProfile = '/user-profile/:userId';

  /// A root path: a request; a guest meets the wall (Story 102.10).
  static const String requestDetail = '/request/:requestId';
  static const String myRequests = '/my-requests';
  static const String dataExport = '/data-export';
  static const String deleteAccount = '/delete-account';

  static String publicProfileOf(String userId) =>
      buildClientPath(publicProfile, params: {'userId': userId});

  static String requestDetailOf(String requestId) =>
      buildClientPath(requestDetail, params: {'requestId': requestId});

  /// [reason] is the `name` of `DeleteAccountReason`.
  static String deleteAccountFor({String? reason}) =>
      buildClientPath(deleteAccount, query: {'reason': reason});
}
