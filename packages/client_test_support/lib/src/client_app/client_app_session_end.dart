import 'dart:convert';
import 'dart:typed_data';

import 'package:client_test_support/src/client_app/client_app_pump.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// An HTTP adapter that refuses every request with [status] (401 by default)
/// and the backend error
/// envelope of [errorCode] (`SESSION_EXPIRED`, `SESSION_REVOKED`,
/// `REFRESH_TOKEN_INVALID`), so the real `AuthInterceptor` of the app ends the
/// session the way a server does (BRQ-01 A18, A19; Story 101.5).
class SessionEndHttpAdapter implements HttpClientAdapter {
  SessionEndHttpAdapter(this.errorCode, {this.status = 401});

  final String errorCode;

  /// The HTTP status of every answer.
  final int status;

  /// How many requests reached the adapter.
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    final body = jsonEncode({
      'message': errorCode,
      'code': status,
      'details': {
        'status_code': status,
        'error_code': errorCode,
        'type': 'none',
      },
    });
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Ends the session of the signed-in viewer as the server does: every
/// request now answers 401 [errorCode] and one protected request is sent, so
/// the refresh answer ends the session and the real interceptor reports it to
/// the app (the "Sign in" dialog or the "signed out" popup). The refresh of
/// the app runs on a Dio of its own, so the refresh path is requested
/// directly: the interceptor treats a 401 of it as the end of the session.
///
/// [requests] protected requests are sent together (a screen sends several):
/// the app must show one dialog only.
Future<void> endSessionThroughTheApp(
  WidgetTester tester, {
  String errorCode = 'SESSION_EXPIRED',
  int requests = 1,
}) async {
  // The server no longer knows the session: its `/v1/users/me` answers 401
  // from now on (the app keeps the stale user until it asks again).
  sl<ClientViewerSession>().viewer = ClientViewer.guest;
  final adapter = SessionEndHttpAdapter(errorCode);
  for (final name in const ['protectedApiClient', 'publicApiClient']) {
    sl<ApiClient>(instanceName: name).createGeneratedClient<void>(
      (dio) => dio.httpClientAdapter = adapter,
    );
  }
  final protected = sl<ApiClient>(instanceName: 'protectedApiClient');
  await tester.runAsync(() async {
    await Future.wait([
      for (var i = 0; i < requests; i++)
        protected
            .createGeneratedClient<Future<void>>(
              (dio) => dio.post<Object?>('/v1/auth/refresh').then((_) {}),
            )
            .catchError((Object _) {}),
    ]);
  });
  await settleApp(tester, seconds: 3);
}
