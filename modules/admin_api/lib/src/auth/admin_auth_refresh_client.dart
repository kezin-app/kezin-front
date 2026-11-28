import 'package:admin_api/gen/api/admin_api.dart';
import 'package:dio/dio.dart';

/// `admin_auth_refresh_token` as a browser sends it.
///
/// The generated `AdminAuthClient.adminAuthRefreshToken` takes a required
/// `kezinStaffRefresh` argument and writes it into a `Cookie` header. A
/// browser app can neither read the httpOnly `kezin_staff_refresh` cookie
/// nor set `Cookie` from script (Decision D-8), so this call sends no cookie
/// argument and no `Authorization` header: the browser attaches the cookie
/// itself because the admin Dio sends credentials. Keep the path, method
/// and response type in step with the generated operation.
class AdminAuthRefreshClient {
  AdminAuthRefreshClient(this._dio);

  /// The operation's path in the contract.
  static const path = '/v1/admin/auth/refresh';

  final Dio _dio;

  Future<AuthStaffSessionResponse> refreshToken({
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.request<Object?>(
      path,
      options: Options(
        method: 'POST',
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
        validateStatus: (status) => status == 200,
      ),
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data is! Map<String, Object?>) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 200,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return AuthStaffSessionResponse.fromJson(data);
  }
}
