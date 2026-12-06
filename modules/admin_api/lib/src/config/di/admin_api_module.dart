import 'package:admin_api/gen/api/admin_api.dart';
import 'package:admin_api/src/auth/admin_auth_refresh_client.dart';
import 'package:admin_api/src/network/accept_language_interceptor.dart';
import 'package:admin_api/src/network/browser_credentials.dart';
import 'package:admin_api/src/network/staff_bearer_interceptor.dart';
import 'package:admin_api/src/network/staff_session_interceptor.dart';
import 'package:admin_api/src/session/staff_access_token_store.dart';
import 'package:admin_api/src/session/staff_session_renewal.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

/// The name of the Dio behind the `/v1/admin` clients.
const adminApiDioName = 'adminApiDio';

/// The `/v1/admin` clients on one Dio: the API base URL, JSON headers,
/// browser credentials, `Accept-Language` on every call, `StaffBearer` on
/// the operations that require it, one session renewal after a `401`, and a
/// Talker log that never prints the `Authorization` value.
@module
abstract class AdminApiModule {
  @Named(adminApiDioName)
  @lazySingleton
  Dio adminApiDio(
    ApiRequestHeadersProvider headersProvider,
    StaffAccessTokenStore tokenStore,
    Talker talker,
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
      StaffSessionInterceptor(dio: dio, renewal: _registeredRenewal),
      TalkerDioLogger(
        talker: talker,
        settings: const TalkerDioLoggerSettings(
          hiddenHeaders: {'authorization'},
          printRequestHeaders: true,
        ),
      ),
    ]);
    return dio;
  }

  @lazySingleton
  AdminApi adminApi(@Named(adminApiDioName) Dio dio) => AdminApi(dio);

  @lazySingleton
  AdminAuthRefreshClient adminAuthRefreshClient(
    @Named(adminApiDioName) Dio dio,
  ) => AdminAuthRefreshClient(dio);
}

/// Resolved when a `401` arrives, not when the Dio is built: the session
/// owner that implements [StaffSessionRenewal] itself depends on the
/// clients built here.
StaffSessionRenewal? _registeredRenewal() {
  final getIt = GetIt.instance;
  return getIt.isRegistered<StaffSessionRenewal>()
      ? getIt<StaffSessionRenewal>()
      : null;
}
