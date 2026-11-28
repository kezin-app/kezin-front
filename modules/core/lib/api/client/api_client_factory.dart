// ignore_for_file: use_setters_to_change_properties, document_ignores

part of 'api_client.dart';

class ApiClientFactory {
  ApiClientFactory({required this.tokenStorage, required this.talker});

  final TokenStorage tokenStorage;
  final Talker talker;
  final List<ApiRequestHeadersProvider> _headersProviders = [];
  Future<void> Function()? _unauthorizedHandler;
  Future<void> Function(SessionEndReason reason)? _sessionEndHandler;
  Future<void> Function(AccountStateReport report)? _accountStateHandler;

  void registerHeadersProvider(ApiRequestHeadersProvider provider) {
    if (_headersProviders.any((item) => identical(item, provider))) {
      return;
    }
    _headersProviders.add(provider);
  }

  /// Called when the session ended, with the reason (Story 101.5); it sees
  /// the same endings as [registerUnauthorizedHandler].
  void registerSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    _sessionEndHandler = handler;
  }

  void unregisterSessionEndHandler(
    Future<void> Function(SessionEndReason reason) handler,
  ) {
    if (identical(_sessionEndHandler, handler)) {
      _sessionEndHandler = null;
    }
  }

  /// Called when an answer shows the account is restricted or pending
  /// deletion (Story 101.6).
  void registerAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    _accountStateHandler = handler;
  }

  void unregisterAccountStateHandler(
    Future<void> Function(AccountStateReport report) handler,
  ) {
    if (identical(_accountStateHandler, handler)) {
      _accountStateHandler = null;
    }
  }

  /// Reason-less handler, kept for apps that only need to know the session
  /// ended.
  void registerUnauthorizedHandler(Future<void> Function() handler) {
    _unauthorizedHandler = handler;
  }

  void unregisterUnauthorizedHandler(Future<void> Function() handler) {
    if (identical(_unauthorizedHandler, handler)) {
      _unauthorizedHandler = null;
    }
  }

  ApiClient createPublic({required ApiConfig config}) {
    return ApiClient._(_createDio(config: config));
  }

  ApiClient createProtected({required ApiConfig config}) {
    final dio = _createDio(config: config);
    final refreshDio = _createDio(config: config);
    dio.interceptors.add(
      AuthInterceptor(
        dio,
        AuthTokenRefresher(
          refreshDio,
          tokenStorage,
          onAccountState: _notifyAccountState,
        ),
        tokenStorage,
        onUnauthorized: _notifyUnauthorized,
        onAccountState: _notifyAccountState,
      ),
    );

    return ApiClient._(dio);
  }

  Future<void> _notifyAccountState(AccountStateReport report) async =>
      _accountStateHandler?.call(report);

  Future<void> _notifyUnauthorized(SessionEndReason reason) async {
    try {
      await _sessionEndHandler?.call(reason);
    } finally {
      await _unauthorizedHandler?.call();
    }
  }

  Dio _createDio({required ApiConfig config}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: kIsWeb ? null : config.sendTimeout,
        headers: config.defaultHeaders,
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            for (final provider in _headersProviders) {
              options.headers.addAll(await provider.headers());
            }
          } on Object catch (error, stackTrace) {
            // A failing provider must fail the request, never leave it
            // waiting.
            talker.handle(error, stackTrace, 'Request headers failed');
            handler.reject(
              DioException(
                requestOptions: options,
                error: error,
                stackTrace: stackTrace,
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );
    dio.interceptors.add(
      TalkerDioLogger(
        talker: talker,
        settings: const TalkerDioLoggerSettings(
          hiddenHeaders: {'authorization'},
          printRequestHeaders: true,
          printResponseTime: true,
        ),
      ),
    );

    return dio;
  }
}
