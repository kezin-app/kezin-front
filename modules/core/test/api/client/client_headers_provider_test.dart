import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockDeviceInfoService extends Mock implements DeviceInfoService {}

const _appInfo = AppInfo(
  appName: 'Kezin',
  packageName: 'kz.kezin',
  version: '1.4.0',
  buildNumber: '12',
  buildSignature: '',
  installerStore: null,
);

void main() {
  late _MockSecureStorage storage;
  late _MockDeviceInfoService deviceInfo;
  String? stored;

  setUp(() {
    storage = _MockSecureStorage();
    deviceInfo = _MockDeviceInfoService();
    stored = null;
    when(
      () => storage.read(key: ClientHeadersProvider.instanceStorageKey),
    ).thenAnswer((_) async => stored);
    when(
      () => storage.write(
        key: ClientHeadersProvider.instanceStorageKey,
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      stored = invocation.namedArguments[#value] as String;
    });
    when(deviceInfo.getAppInfo).thenAnswer((_) async => _appInfo);
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('creates one random instance value per install and keeps it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final headers = await ClientHeadersProvider(storage, deviceInfo).headers();

    final instance = headers[ClientHeadersProvider.instanceHeader] as String;
    expect(instance, hasLength(32));
    expect(instance, matches(RegExp(r'^[A-Za-z0-9]{32}$')));
    expect(stored, instance);
    expect(headers[ClientHeadersProvider.platformHeader], 'ios');
    expect(headers[ClientHeadersProvider.appVersionHeader], '1.4.0');

    // A new provider (next launch) reads the stored value.
    final again = await ClientHeadersProvider(storage, deviceInfo).headers();
    expect(again[ClientHeadersProvider.instanceHeader], instance);
    verify(
      () => storage.write(
        key: ClientHeadersProvider.instanceStorageKey,
        value: any(named: 'value'),
      ),
    ).called(1);
  });

  test('reads storage once per provider', () async {
    stored = 'a' * 32;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final provider = ClientHeadersProvider(storage, deviceInfo);

    await provider.headers();
    final headers = await provider.headers();

    expect(headers[ClientHeadersProvider.instanceHeader], 'a' * 32);
    expect(headers[ClientHeadersProvider.platformHeader], 'android');
    verify(
      () => storage.read(key: ClientHeadersProvider.instanceStorageKey),
    ).called(1);
  });

  test('omits the platform outside iOS, Android and web', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    final headers = await ClientHeadersProvider(storage, deviceInfo).headers();

    expect(headers.containsKey(ClientHeadersProvider.platformHeader), isFalse);
  });
}
