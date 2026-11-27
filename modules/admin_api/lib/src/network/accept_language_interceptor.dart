import 'package:core/core.dart';
import 'package:dio/dio.dart';

/// Adds the headers of the registered [ApiRequestHeadersProvider] (the
/// admin sends the system language as `Accept-Language`) to every call.
class AcceptLanguageInterceptor extends Interceptor {
  AcceptLanguageInterceptor(this._headersProvider);

  final ApiRequestHeadersProvider _headersProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.addAll(await _headersProvider.headers());
    handler.next(options);
  }
}
