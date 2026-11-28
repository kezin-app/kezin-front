abstract final class ClientProfileApiEndpoints {
  static const String me = '/users/me';

  /// Contract `users_get_current_user`.
  static const String currentUser = '/v1/users/me';
  static const String profile = '$me/profile';
  static const String avatar = '$me/avatar';
  static const String accountDeletion = '$me/delete-request';
  static const String sessions = '/auth/sessions';

  /// Contract `auth_sign_out`.
  static const String signOut = '/v1/auth/sign-out';

  static String session(String sessionId) => '$sessions/$sessionId';
}
