import 'package:admin_api/src/failures/admin_api_failure.dart';
import 'package:admin_api/src/failures/admin_api_failure_x.dart';
import 'package:admin_api/src/network/staff_bearer_interceptor.dart';
import 'package:admin_api/src/session/staff_session_renewal.dart';
import 'package:dio/dio.dart';

/// Handles a `401` on a `StaffBearer` call: asks the registered
/// [StaffSessionRenewal] once and, when it renews the session, sends the
/// request again (once) with the new token. Calls without `StaffBearer`
/// (sign-in, password setup, refresh), retried calls and calls marked with
/// [skipRenewalKey] (sign-out) are passed through unchanged.
class StaffSessionInterceptor extends Interceptor {
  StaffSessionInterceptor({
    required this._dio,
    required this._renewal,
  });

  /// Set on the retried request so a second `401` is not renewed again.
  static const retriedKey = 'kezin.staffSession.retried';

  /// Set by a caller whose `401` must not trigger a renewal (sign-out).
  static const skipRenewalKey = 'kezin.staffSession.skipRenewal';

  static const _authorizationHeader = 'Authorization';
  static const _bearerPrefix = 'Bearer ';

  final Dio _dio;
  final StaffSessionRenewal? Function() _renewal;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final renewal = _shouldRenew(err) ? _renewal() : null;
    if (renewal == null) {
      handler.next(err);
      return;
    }

    final failure = err.toAdminApiFailure(source: '$runtimeType.onError');
    final bool renewed;
    try {
      renewed = await renewal.renewAfterUnauthorized(
        sentToken: _sentToken(options.headers[_authorizationHeader]),
        errorCode: failure is AdminApiFailure ? failure.errorCode : null,
      );
    } on Object {
      // A renewal that throws must still answer the request: a handler left
      // open keeps every screen waiting on it loading for good.
      handler.next(err);
      return;
    }
    if (!renewed) {
      handler.next(err);
      return;
    }

    final retry = options.copyWith(
      extra: {...options.extra, retriedKey: true},
      headers: Map<String, dynamic>.of(options.headers)
        ..remove(_authorizationHeader),
    );
    try {
      handler.resolve(await _dio.fetch<Object?>(retry));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on Object {
      handler.next(err);
    }
  }

  static bool _shouldRenew(DioException err) {
    final extra = err.requestOptions.extra;
    return err.type == DioExceptionType.badResponse &&
        err.response?.statusCode == 401 &&
        StaffBearerInterceptor.requiresStaffBearer(
          extra[StaffBearerInterceptor.securityKey],
        ) &&
        extra[retriedKey] != true &&
        extra[skipRenewalKey] != true;
  }

  static String? _sentToken(Object? authorization) =>
      authorization is String && authorization.startsWith(_bearerPrefix)
      ? authorization.substring(_bearerPrefix.length)
      : null;
}
