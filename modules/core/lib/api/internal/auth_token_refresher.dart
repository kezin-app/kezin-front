import 'package:core/api/storage/token_storage.dart';
import 'package:dio/dio.dart';

/// Rotates the token pair with `POST /v1/auth/refresh` (contract
/// `auth_refresh_token`): the refresh token goes in the body, the new pair
/// comes back in `tokens` (`AuthRefreshResponse`).
class AuthTokenRefresher {
  AuthTokenRefresher(this._dio, this._tokenStorage);

  static const refreshPath = '/v1/auth/refresh';

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<void> refresh() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) {
      throw StateError('No refresh token');
    }

    final response = await _dio.post<Map<String, dynamic>>(
      refreshPath,
      data: {'refresh_token': refreshToken},
    );

    final tokens = response.data?['tokens'];
    if (response.statusCode != 200 || tokens is! Map<String, dynamic>) {
      throw StateError('Token refresh failed');
    }

    final newAccessToken = tokens['access_token'];
    final newRefreshToken = tokens['refresh_token'];
    if (newAccessToken is! String || newRefreshToken is! String) {
      throw StateError('Missing tokens in the refresh response');
    }

    // The refresh token is single use and rotated: the new one is written
    // first, and a failed write clears both instead of keeping the
    // consumed one.
    try {
      await _tokenStorage.saveRefreshToken(newRefreshToken);
      await _tokenStorage.saveAccessToken(newAccessToken);
    } on Object {
      await _tokenStorage.clearTokens();
      rethrow;
    }
  }
}
