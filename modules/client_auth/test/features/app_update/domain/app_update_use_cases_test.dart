import 'dart:async';

import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_update_storage_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConfig extends Mock implements AppConfigRepository {}

class _MockDismissal extends Mock implements AppUpdateDismissalStore {}

class _MockOpener extends Mock implements StoreOpener {}

const _storeUrl = 'https://apps.apple.com/app/kezin/id1';

AppVersionGate _gate(AppUpdateKind kind, {String latest = '1.4.0'}) =>
    AppVersionGate(kind: kind, latestVersion: latest, storeUrl: _storeUrl);

void main() {
  setUpAll(() => registerFallbackValue(Uri()));

  group('LoadAppUpdateUseCase', () {
    late _MockConfig config;
    late _MockDismissal dismissal;
    late LoadAppUpdateUseCase useCase;
    final start = DateTime.utc(2026, 11, 28, 10);

    setUp(() {
      config = _MockConfig();
      dismissal = _MockDismissal();
      when(() => dismissal.read()).thenAnswer((_) async => null);
      useCase = LoadAppUpdateUseCase(config, dismissal);
    });

    void answer(AppVersionGate? gate) => when(
      () => config.versionGate(),
    ).thenAnswer((_) async => Right(gate));

    Future<Either<Failure, AppUpdate>> at(DateTime time) => withClock(
      Clock.fixed(time),
      () => useCase(const NoParams()),
    );

    test('up to date shows nothing', () async {
      answer(_gate(AppUpdateKind.none));

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(AppUpdate.none()),
      );
    });

    test('no version gate shows nothing', () async {
      answer(null);

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(AppUpdate.none()),
      );
    });

    test('an optional update carries the latest version (AC16)', () async {
      answer(_gate(AppUpdateKind.optional));

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(
          AppUpdate.optional(latestVersion: '1.4.0', storeUrl: _storeUrl),
        ),
      );
    });

    test('a mandatory update carries the store URL (AC17)', () async {
      answer(_gate(AppUpdateKind.mandatory));

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(
          AppUpdate.mandatory(storeUrl: _storeUrl),
        ),
      );
    });

    test('a dismissed version stays hidden, a newer one shows (A23)', () async {
      when(() => dismissal.read()).thenAnswer((_) async => '1.4.0');
      answer(_gate(AppUpdateKind.optional));
      expect(
        await at(start),
        const Right<Failure, AppUpdate>(AppUpdate.none()),
      );

      // The cached gate is re-judged against the dismissal.
      when(() => dismissal.read()).thenAnswer((_) async => '1.3.0');
      expect(
        await at(start),
        const Right<Failure, AppUpdate>(
          AppUpdate.optional(latestVersion: '1.4.0', storeUrl: _storeUrl),
        ),
      );
    });

    test('a new latest version shows after an older dismissal', () async {
      when(() => dismissal.read()).thenAnswer((_) async => '1.4.0');
      answer(_gate(AppUpdateKind.optional, latest: '1.5.0'));

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(
          AppUpdate.optional(latestVersion: '1.5.0', storeUrl: _storeUrl),
        ),
      );
    });

    test('a dismissal never hides a mandatory update', () async {
      when(() => dismissal.read()).thenAnswer((_) async => '1.4.0');
      answer(_gate(AppUpdateKind.mandatory));

      expect(
        await at(start),
        const Right<Failure, AppUpdate>(
          AppUpdate.mandatory(storeUrl: _storeUrl),
        ),
      );
    });

    test('an unreadable dismissal shows the banner', () async {
      when(() => dismissal.read()).thenThrow(Exception('storage'));
      answer(_gate(AppUpdateKind.optional));

      expect((await at(start)).isRight(), isTrue);
      expect(
        (await at(start)).getOrElse(() => const AppUpdate.none()),
        isA<AppUpdateOptional>(),
      );
    });

    test('reuses the answer within 5 minutes and reads again after', () async {
      answer(_gate(AppUpdateKind.optional));

      await at(start);
      await at(start.add(const Duration(minutes: 4, seconds: 59)));
      verify(() => config.versionGate()).called(1);

      await at(start.add(const Duration(minutes: 6)));
      verify(() => config.versionGate()).called(1);
    });

    test('a failed read is a failure and is not cached', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => config.versionGate())
          .thenAnswer((_) async => const Left(failure));
      expect(await at(start), const Left<Failure, AppUpdate>(failure));

      answer(_gate(AppUpdateKind.none));
      expect((await at(start)).isRight(), isTrue);
      verify(() => config.versionGate()).called(2);
    });

    test('a repository that throws is a failure', () async {
      when(() => config.versionGate()).thenThrow(Exception('boom'));

      final result = await at(start);

      expect(
        result.swap().getOrElse(() => throw StateError('no')),
        isA<UnknownFailure>(),
      );
    });

    test('calls made while a read runs share it', () async {
      final slow = Completer<Either<Failure, AppVersionGate?>>();
      when(() => config.versionGate()).thenAnswer((_) => slow.future);

      final first = at(start);
      final second = at(start);
      slow.complete(Right(_gate(AppUpdateKind.none)));
      await Future.wait([first, second]);

      verify(() => config.versionGate()).called(1);
    });
  });

  group('DismissAppUpdateUseCase', () {
    late _MockDismissal store;
    late DismissAppUpdateUseCase useCase;

    setUp(() {
      store = _MockDismissal();
      useCase = DismissAppUpdateUseCase(store);
    });

    test('stores the dismissed version', () async {
      when(() => store.write(any())).thenAnswer((_) async {});

      expect(await useCase('1.4.0'), const Right<Failure, Unit>(unit));
      verify(() => store.write('1.4.0')).called(1);
    });

    test('a write that fails is a storage failure', () async {
      when(() => store.write(any())).thenThrow(Exception('disk'));

      expect(
        await useCase('1.4.0'),
        const Left<Failure, Unit>(
          AppUpdateStorageFailure(source: 'DismissAppUpdateUseCase'),
        ),
      );
    });
  });

  group('OpenStoreUseCase', () {
    late _MockOpener opener;
    late OpenStoreUseCase useCase;
    const unavailable = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: 'OpenStoreUseCase'),
    );

    setUp(() {
      opener = _MockOpener();
      useCase = OpenStoreUseCase(opener);
    });

    test('opens the store page', () async {
      when(() => opener.open(any())).thenAnswer((_) async => true);

      expect(await useCase(_storeUrl), const Right<Failure, Unit>(unit));
      verify(() => opener.open(Uri.parse(_storeUrl))).called(1);
    });

    test('a launch that fails keeps the failure (A24)', () async {
      when(() => opener.open(any())).thenAnswer((_) async => false);

      expect(await useCase(_storeUrl), unavailable);
    });

    test('a launch that throws is the same failure', () async {
      when(() => opener.open(any())).thenThrow(Exception('platform'));

      expect(await useCase(_storeUrl), unavailable);
    });

    test('a null, empty or unsafe URL is never launched', () async {
      for (final url in [
        null,
        '',
        'javascript:alert(1)',
        'file:///etc/hosts',
      ]) {
        expect(await useCase(url), unavailable, reason: '$url');
      }
      verifyNever(() => opener.open(any()));
    });
  });
}
