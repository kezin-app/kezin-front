import 'package:client_auth/src/features/app_update/data/api/kezin_app_config_api.dart';
import 'package:client_auth/src/features/app_update/data/datasources/app_config_remote_data_source.dart';
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart';
import 'package:client_auth/src/features/app_update/data/storage/local_app_update_dismissal_store.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AppConfigRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

Map<String, Object?> _gate(String update, {String? storeUrl}) => {
  'platform': 'ios',
  'latest_version': '1.4.0',
  'minimum_version': '1.2.0',
  'update': update,
  'store_url': storeUrl,
};

void main() {
  group('AppConfigRepositoryImpl', () {
    late _MockRemote remote;
    late AppConfigRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      repository = AppConfigRepositoryImpl(remote);
    });

    test('maps the version gate', () async {
      for (final (update, kind) in [
        ('none', AppUpdateKind.none),
        ('optional', AppUpdateKind.optional),
        ('mandatory', AppUpdateKind.mandatory),
      ]) {
        when(() => remote.getConfig()).thenAnswer(
          (_) async => AppConfigResponse(
            versionGate: AppConfigVersionGate.fromJson(
              _gate(update, storeUrl: 'https://store.example/kezin'),
            ),
          ),
        );

        final result = await repository.versionGate();

        expect(
          result.getOrElse(() => null),
          AppVersionGate(
            kind: kind,
            latestVersion: '1.4.0',
            storeUrl: 'https://store.example/kezin',
          ),
        );
      }
    });

    test('the full contract response decodes, extra keys included', () {
      final response = AppConfigResponse.fromJson({
        'version_gate': _gate('optional'),
        'map': {'tile_url_template': 'https://tile.example/{z}/{x}/{y}.png'},
        'limits': {'otp_code_length': 6, 'added_later': 1},
        'fetched_at': '2026-11-28T10:00:00Z',
      });

      expect(response.versionGate?.update, AppConfigVersionGateUpdate.optional);
      expect(response.versionGate?.storeUrl, isNull);
    });

    test('no version gate maps to null', () async {
      when(() => remote.getConfig()).thenAnswer(
        (_) async => const AppConfigResponse(versionGate: null),
      );

      final result = await repository.versionGate();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => null), isNull);
    });

    test('transport and server failures become failures', () async {
      for (final status in [404, 429, 500]) {
        final request = RequestOptions(path: '/v1/app-config');
        when(() => remote.getConfig()).thenThrow(
          DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            response: Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: status,
              data: const <String, dynamic>{
                'message': 'x',
                'code': 0,
                'details': <String, dynamic>{},
              },
            ),
          ),
        );

        expect(
          (await repository.versionGate()).isLeft(),
          isTrue,
          reason: '$status',
        );
      }
    });

    test('a malformed response is an invalid response', () async {
      when(() => remote.getConfig()).thenThrow(const FormatException('bad'));
      expect(
        (await repository.versionGate()).swap().getOrElse(
          () => throw StateError('no'),
        ),
        isA<InvalidResponseFailure>(),
      );

      when(() => remote.getConfig()).thenThrow(
        TypeError(),
      );
      expect(
        (await repository.versionGate()).swap().getOrElse(
          () => throw StateError('no'),
        ),
        isA<InvalidResponseFailure>(),
      );
    });
  });

  group('LocalAppUpdateDismissalStore', () {
    test('keeps the dismissed version under its key', () async {
      final storage = _MockStorage();
      final values = <String, String>{};
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((i) async {
        values[i.namedArguments[#key] as String] =
            i.namedArguments[#value] as String;
      });
      when(() => storage.read(key: any(named: 'key'))).thenAnswer(
        (i) async => values[i.namedArguments[#key] as String],
      );
      final store = LocalAppUpdateDismissalStore(storage);

      expect(await store.read(), isNull);
      await store.write('1.4.0');

      expect(values, {LocalAppUpdateDismissalStore.key: '1.4.0'});
      expect(await store.read(), '1.4.0');
    });
  });
}
