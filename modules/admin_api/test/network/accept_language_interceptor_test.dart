import 'package:admin_api/src/network/accept_language_interceptor.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

void main() {
  test('adds the provider headers to every request', () async {
    final provider = _MockHeadersProvider();
    final handler = _MockRequestInterceptorHandler();
    when(provider.headers).thenAnswer((_) async => {'Accept-Language': 'kk'});
    final options = RequestOptions(
      path: '/v1/admin/auth/sign-in',
      headers: {'Accept': 'application/json'},
    );

    await AcceptLanguageInterceptor(provider).onRequest(options, handler);

    expect(options.headers['Accept-Language'], 'kk');
    expect(options.headers['Accept'], 'application/json');
    verify(() => handler.next(options)).called(1);
  });
}
