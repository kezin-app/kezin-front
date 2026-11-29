import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_remote_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/repositories/user_preferences_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockLocal extends Mock implements UserPreferencesLocalDataSource {}

class _MockRemote extends Mock implements UserPreferencesRemoteDataSource {}

class _MockSync extends Mock implements InterfaceLanguageSync {}

void main() {
  late _MockLocal local;
  late _MockSync sync;
  late UserPreferencesRepositoryImpl repository;

  setUp(() {
    local = _MockLocal();
    sync = _MockSync();
    repository = UserPreferencesRepositoryImpl(local, _MockRemote(), sync);
    when(
      () => local.setUserPreference(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => local.removeUserPreference(key: any(named: 'key')),
    ).thenAnswer((_) async {});
    when(() => sync.push(any())).thenAnswer((_) async {});
  });

  test('a chosen language is stored and sent to the settings', () async {
    final result = await repository.setLanguage(UserLanguage.kk);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(
      () => local.setUserPreference(key: 'language_code', value: 'kk'),
    ).called(1);
    verify(() => sync.push('kk')).called(1);
  });

  test('"system default" removes the stored language and says so', () async {
    final result = await repository.setLanguage(null);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(() => local.removeUserPreference(key: 'language_code')).called(1);
    verify(() => sync.push(null)).called(1);
  });

  test('a guest or an offline device keeps the choice on the device', () async {
    when(() => sync.push(any())).thenThrow(Exception('401'));

    final result = await repository.setLanguage(UserLanguage.ru);
    await Future<void>.delayed(Duration.zero);

    expect(result.isRight(), isTrue);
    verify(
      () => local.setUserPreference(key: 'language_code', value: 'ru'),
    ).called(1);
  });
}
