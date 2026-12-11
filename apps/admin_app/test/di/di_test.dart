import 'package:admin_api/admin_api.dart';
import 'package:admin_app/di/di.dart';
import 'package:admin_app/src/common/config/network/admin_accept_language_headers_provider.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAdapter extends Mock implements HttpClientAdapter {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => registerFallbackValue(RequestOptions()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await configureDependencies();
  });

  tearDown(sl.reset);

  test("the admin Dio sends the language of the app's provider", () async {
    final adapter = _MockAdapter();
    when(
      () => adapter.fetch(any(), any(), any()),
    ).thenAnswer((_) async => ResponseBody.fromString('', 200));
    final dio = sl<Dio>(instanceName: adminApiDioName)
      ..httpClientAdapter = adapter;

    await dio.get<void>('/v1/admin/auth/me');

    final request =
        verify(() => adapter.fetch(captureAny(), any(), any())).captured.single
            as RequestOptions;
    final provider = sl<ApiRequestHeadersProvider>();
    expect(provider, isA<AdminAcceptLanguageHeadersProvider>());
    expect(
      request.headers,
      containsPair(
        'Accept-Language',
        (await provider.headers())['Accept-Language'],
      ),
    );
  });

  test('admin_moderation brings the browser push gateway', () async {
    final permission = await sl<StaffWebPushGateway>().permission();

    expect(
      permission,
      const Right<Failure, WebPushPermission>(WebPushPermission.unsupported),
    );
  });
}
