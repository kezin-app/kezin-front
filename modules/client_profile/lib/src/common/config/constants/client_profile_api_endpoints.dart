abstract final class ClientProfileApiEndpoints {
  static const String me = '/users/me';

  /// Contract `users_get_current_user`.
  static const String currentUser = '/v1/users/me';
  static const String profile = '$me/profile';
  static const String avatar = '$me/avatar';
  static const String accountDeletion = '$me/delete-request';
  static const String sessions = '/auth/sessions';
  static const String logOut = '/auth/logout';

  static String session(String sessionId) => '$sessions/$sessionId';
}
