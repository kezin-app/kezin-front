import 'package:admin_api/src/session/staff_access_token_store.dart';
import 'package:dio/dio.dart';

/// Adds `Authorization: Bearer <token>` to the operations whose OpenAPI
/// security lists `StaffBearer` (the generated client puts it in
/// `options.extra['openapi.security']`), and only when a token is held.
/// Sign-in, password setup and refresh have no security entry, so they are
/// sent without the token.
class StaffBearerInterceptor extends Interceptor {
  StaffBearerInterceptor(this._tokenStore);

  final StaffAccessTokenStore _tokenStore;

  static const securityKey = 'openapi.security';
  static const schemeName = 'StaffBearer';
  static const _authorizationHeader = 'Authorization';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStore.token;
    if (token != null &&
        token.isNotEmpty &&
        requiresStaffBearer(options.extra[securityKey])) {
      options.headers[_authorizationHeader] = 'Bearer $token';
    }
    handler.next(options);
  }

  /// Whether an operation's OpenAPI [security] entry names `StaffBearer`.
  static bool requiresStaffBearer(Object? security) =>
      security is List &&
      security.any(
        (requirement) =>
            requirement is Map && requirement.containsKey(schemeName),
      );
}
