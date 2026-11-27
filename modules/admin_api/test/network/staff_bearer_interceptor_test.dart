import 'package:admin_api/admin_api.dart';
import 'package:admin_api/src/network/staff_bearer_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

void main() {
  late StaffAccessTokenStore tokenStore;
  late StaffBearerInterceptor interceptor;
  late _MockRequestInterceptorHandler handler;

  setUpAll(() => registerFallbackValue(RequestOptions()));

  setUp(() {
    tokenStore = StaffAccessTokenStore();
    interceptor = StaffBearerInterceptor(tokenStore);
    handler = _MockRequestInterceptorHandler();
  });

  RequestOptions request({Object? security}) => RequestOptions(
    path: '/v1/admin/auth/me',
    extra: {'openapi.security': ?security},
  );

  const staffBearer = [
    {'StaffBearer': <String>[]},
  ];

  test('adds the bearer token when the operation lists StaffBearer', () {
    tokenStore.save('access-1');
    final options = request(security: staffBearer);

    interceptor.onRequest(options, handler);

    expect(options.headers['Authorization'], 'Bearer access-1');
    verify(() => handler.next(options)).called(1);
  });

  test('sends no token when the operation has no security entry', () {
    tokenStore.save('access-1');
    final options = request();

    interceptor.onRequest(options, handler);

    expect(options.headers.containsKey('Authorization'), isFalse);
    verify(() => handler.next(options)).called(1);
  });

  test('sends no token when the security lists another scheme', () {
    tokenStore.save('access-1');
    final options = request(
      security: const [
        {'UserBearer': <String>[]},
      ],
    );

    interceptor.onRequest(options, handler);

    expect(options.headers.containsKey('Authorization'), isFalse);
  });

  test('sends no token when none is held', () {
    final options = request(security: staffBearer);

    interceptor.onRequest(options, handler);

    expect(options.headers.containsKey('Authorization'), isFalse);
    verify(() => handler.next(options)).called(1);
  });

  test('stops sending the token after the store is cleared', () {
    tokenStore
      ..save('access-1')
      ..clear();
    final options = request(security: staffBearer);

    interceptor.onRequest(options, handler);

    expect(options.headers.containsKey('Authorization'), isFalse);
  });
}
