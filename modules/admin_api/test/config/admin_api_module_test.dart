import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../support/recording_adapter.dart';

class _Module extends AdminApiModule {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockRenewal extends Mock implements StaffSessionRenewal {}

class _RecordingTalkerObserver extends TalkerObserver {
  final messages = <String>[];

  @override
  void onLog(TalkerData log) => messages.add(log.generateTextMessage());
}

void main() {
  late StaffAccessTokenStore tokenStore;
  late RecordingAdapter adapter;
  late AdminApi api;
  late AdminAuthRefreshClient refreshClient;
  late _MockRenewal renewal;
  late Talker talker;
  late _RecordingTalkerObserver logs;

  setUp(() async {
    await GetIt.instance.reset();
    tokenStore = StaffAccessTokenStore();
    logs = _RecordingTalkerObserver();
    talker = Talker(observer: logs);
    final headersProvider = _MockHeadersProvider();
    when(
      headersProvider.headers,
    ).thenAnswer((_) async => {'Accept-Language': 'kk'});
    final module = _Module();
    final dio = module.adminApiDio(headersProvider, tokenStore, talker);
    adapter = RecordingAdapter((_) => (status: 200, body: meBody()));
    dio.httpClientAdapter = adapter;
    api = module.adminApi(dio);
    refreshClient = module.adminAuthRefreshClient(dio);
    renewal = _MockRenewal();
  });

  tearDown(() => GetIt.instance.reset());

  void registerRenewal() =>
      GetIt.instance.registerSingleton<StaffSessionRenewal>(renewal);

  void stubRenewal(bool Function() answer) => when(
    () => renewal.renewAfterUnauthorized(
      sentToken: any(named: 'sentToken'),
      errorCode: any(named: 'errorCode'),
    ),
  ).thenAnswer((_) async => answer());

  String? authorization(RequestOptions options) =>
      options.headers['Authorization'] as String?;

  test('a StaffBearer call carries the token and the language', () async {
    tokenStore.save('access-1');

    final me = await api.adminAuth.adminAuthGetCurrentStaff();

    expect(me.staff.email, 'admin@example.test');
    final request = adapter.requests.single;
    expect(request.path, '/v1/admin/auth/me');
    expect(authorization(request), 'Bearer access-1');
    expect(request.headers['Accept-Language'], 'kk');
  });

  test('a request is logged without the Authorization value', () async {
    tokenStore.save('access-secret');

    await api.adminAuth.adminAuthGetCurrentStaff();

    final logged = logs.messages.join('\n');
    expect(logged, contains('/v1/admin/auth/me'));
    expect(logged, isNot(contains('access-secret')));
  });

  test('the refresh call sends no token and no cookie', () async {
    tokenStore.save('access-1');
    adapter.reply = (_) => (status: 200, body: sessionBody('access-2'));

    final session = await refreshClient.refreshToken();

    expect(session.accessToken, 'access-2');
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, AdminAuthRefreshClient.path);
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(request.headers.containsKey('Cookie'), isFalse);
    expect(request.headers['Accept-Language'], 'kk');
  });

  test('a 401 renews once and retries with the new token', () async {
    registerRenewal();
    tokenStore.save('access-old');
    stubRenewal(() {
      tokenStore.save('access-new');
      return true;
    });
    adapter.reply = (options) => authorization(options) == 'Bearer access-new'
        ? (status: 200, body: meBody())
        : (status: 401, body: errorBody(401, 'TOKEN_EXPIRED'));

    final me = await api.adminAuth.adminAuthGetCurrentStaff();

    expect(me.staff.userId, 'staff-1');
    expect(adapter.requests.map(authorization), [
      'Bearer access-old',
      'Bearer access-new',
    ]);
    verify(
      () => renewal.renewAfterUnauthorized(
        sentToken: 'access-old',
        errorCode: 'TOKEN_EXPIRED',
      ),
    ).called(1);
  });

  test('a second 401 after the retry is not renewed again', () async {
    registerRenewal();
    tokenStore.save('access-old');
    stubRenewal(() {
      tokenStore.save('access-new');
      return true;
    });
    adapter.reply = (_) => (status: 401, body: errorBody(401, 'INVALID_TOKEN'));

    await expectLater(
      api.adminAuth.adminAuthGetCurrentStaff(),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(adapter.requests, hasLength(2));
    verify(
      () => renewal.renewAfterUnauthorized(
        sentToken: any(named: 'sentToken'),
        errorCode: any(named: 'errorCode'),
      ),
    ).called(1);
  });

  test('a refused renewal fails the call without a retry', () async {
    registerRenewal();
    tokenStore.save('access-old');
    stubRenewal(() => false);
    adapter.reply = (_) =>
        (status: 401, body: errorBody(401, 'SESSION_IDLE_EXPIRED'));

    await expectLater(
      api.adminAuth.adminAuthGetCurrentStaff(),
      throwsA(isA<DioException>()),
    );
    expect(adapter.requests, hasLength(1));
    verify(
      () => renewal.renewAfterUnauthorized(
        sentToken: 'access-old',
        errorCode: 'SESSION_IDLE_EXPIRED',
      ),
    ).called(1);
  });

  test('a call marked skipRenewal is not renewed', () async {
    registerRenewal();
    tokenStore.save('access-old');
    adapter.reply = (_) => (status: 401, body: errorBody(401, 'TOKEN_EXPIRED'));

    await expectLater(
      api.adminAuth.adminAuthSignOut(
        options: Options(
          extra: const {StaffSessionInterceptor.skipRenewalKey: true},
        ),
      ),
      throwsA(isA<DioException>()),
    );
    verifyNever(
      () => renewal.renewAfterUnauthorized(
        sentToken: any(named: 'sentToken'),
        errorCode: any(named: 'errorCode'),
      ),
    );
  });

  test('a 401 on a call without StaffBearer is not renewed', () async {
    registerRenewal();
    adapter.reply = (_) =>
        (status: 401, body: errorBody(401, 'REFRESH_TOKEN_INVALID'));

    await expectLater(
      refreshClient.refreshToken(),
      throwsA(isA<DioException>()),
    );
    verifyNever(
      () => renewal.renewAfterUnauthorized(
        sentToken: any(named: 'sentToken'),
        errorCode: any(named: 'errorCode'),
      ),
    );
  });

  test('without a registered renewal a 401 fails as it is', () async {
    tokenStore.save('access-old');
    adapter.reply = (_) => (status: 401, body: errorBody(401, 'TOKEN_EXPIRED'));

    await expectLater(
      api.adminAuth.adminAuthGetCurrentStaff(),
      throwsA(isA<DioException>()),
    );
    expect(adapter.requests, hasLength(1));
  });
}
