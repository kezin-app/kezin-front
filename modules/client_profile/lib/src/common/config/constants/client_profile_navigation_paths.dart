abstract final class ClientProfileNavigationPaths {
  static const String register = 'register';
  static const String restricted = 'restricted';
  static const String deletion = 'deletion';
  static const String profile = 'profile';

  /// A root path: the route sits over the whole app (Story 102.2, D2).
  static const String publicProfile = '/user-profile';
  static const String dataExport = '/data-export';
  static const String myRequests = '/my-requests';
  static const String requestDetail = '/request';
  static const String deleteAccount = '/delete-account';
  static const String profileEdit = 'edit';
  static const String profileEditor = 'editor';
  static const String sessions = 'devices';
}
