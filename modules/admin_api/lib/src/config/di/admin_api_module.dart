import 'package:admin_api/gen/api/admin_api.dart';
import 'package:admin_api/src/network/accept_language_interceptor.dart';
import 'package:admin_api/src/network/browser_credentials.dart';
import 'package:admin_api/src/network/staff_bearer_interceptor.dart';
import 'package:admin_api/src/session/staff_access_token_store.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The generated `/v1/admin` client on its own Dio: the API base URL, JSON
/// headers, browser credentials, `Accept-Language` on every call and
/// `StaffBearer` on the operations that require it.
@module
abstract class AdminApiModule {
  @lazySingleton
  AdminApi adminApi(
    ApiRequestHeadersProvider headersProvider,
    StaffAccessTokenStore tokenStore,
  ) {
    const config = ApiConfig(baseUrl: '');
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.api.url,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        headers: config.defaultHeaders,
      ),
    );
    useBrowserCredentials(dio);
    dio.interceptors.addAll([
      AcceptLanguageInterceptor(headersProvider),
      StaffBearerInterceptor(tokenStore),
    ]);
    return AdminApi(dio);
  }
}
