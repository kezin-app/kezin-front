import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/feed_mode/data/api/kezin_feed_mode_api.dart';
import 'package:client_feed/src/common/feed_mode/data/datasources/feed_mode_remote_data_source.dart';
import 'package:client_feed/src/common/feed_mode/data/repositories/feed_mode_repository_impl.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_cache_key.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/load_feed_mode_use_case.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/set_feed_mode_use_case.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/feed_mode/presentation/widgets/feed_mode_switch.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

class _MockRemote extends Mock implements FeedModeRemoteDataSource {}

class _MockStorage extends Mock implements LocalStorage {}

class _MockModes extends Mock implements FeedModeRepository {}

class _MockTokens extends Mock implements SessionStatusRepository {}

class _MockLoad extends Mock implements LoadFeedModeUseCase {}

class _MockSet extends Mock implements SetFeedModeUseCase {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(FeedMode.personalized);
    registerFallbackValue(const NoParams());
  });

  group('FeedMode', () {
    test('reads the wire value, an unknown one as personalized', () {
      expect(FeedMode.fromWire('non_personalized'), FeedMode.nonPersonalized);
      expect(FeedMode.fromWire('personalized'), FeedMode.personalized);
      expect(FeedMode.fromWire('other'), FeedMode.personalized);
      expect(FeedMode.fromWire(null), FeedMode.personalized);
    });

    test('the cache key carries the city and the mode, never a user id', () {
      expect(feedFirstPageCacheKey(), 'feed_first_page_default_server');
      expect(
        feedFirstPageCacheKey(
          cityId: 'c-1',
          mode: FeedMode.nonPersonalized,
        ),
        'feed_first_page_c-1_non_personalized',
      );
    });
  });

  group('FeedModeRepositoryImpl', () {
    late _MockRemote remote;
    late _MockStorage storage;
    late FeedModeRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      storage = _MockStorage();
      repository = FeedModeRepositoryImpl(remote, storage);
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => storage.delete(key: any(named: 'key')),
      ).thenAnswer((_) async {});
    });

    test('a guest without a stored value is personalized', () async {
      when(
        () => storage.read(key: FeedModeRepositoryImpl.guestModeKey),
      ).thenAnswer((_) async => null);

      expect((await repository.readGuestMode()).value, FeedMode.personalized);
    });

    test('a guest value is kept on the device only', () async {
      when(
        () => storage.read(key: FeedModeRepositoryImpl.guestModeKey),
      ).thenAnswer((_) async => 'non_personalized');

      final saved = await repository.writeGuestMode(FeedMode.nonPersonalized);

      expect(saved.isRight(), isTrue);
      verify(
        () => storage.write(
          key: FeedModeRepositoryImpl.guestModeKey,
          value: 'non_personalized',
        ),
      ).called(1);
      verifyNever(() => remote.writeFeedMode(any()));
      expect(
        (await repository.readGuestMode()).value,
        FeedMode.nonPersonalized,
      );
    });

    test('an unreadable device value is a failure', () async {
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenThrow(StateError('boom'));

      expect((await repository.readGuestMode()).isLeft(), isTrue);
    });

    test('a failed device write is a failure', () async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenThrow(StateError('boom'));

      final result = await repository.writeGuestMode(FeedMode.personalized);

      expect(result.isLeft(), isTrue);
    });

    test('a user reads the mode from the server', () async {
      when(
        () => remote.readFeedMode(),
      ).thenAnswer((_) async => 'non_personalized');

      final result = await repository.readUserMode();

      expect(result, const Right<Failure, FeedMode>(FeedMode.nonPersonalized));
    });

    test('a user saves the mode and drops the cached page', () async {
      when(() => remote.writeFeedMode(any())).thenAnswer(
        (_) async => 'non_personalized',
      );

      final result = await repository.writeUserMode(FeedMode.nonPersonalized);

      expect(result.isRight(), isTrue);
      verify(() => remote.writeFeedMode('non_personalized')).called(1);
      verify(
        () => storage.delete(key: 'feed_first_page_default_server'),
      ).called(1);
    });

    test('a failed save keeps the cache and is a failure', () async {
      when(() => remote.writeFeedMode(any())).thenThrow(
        StateError('does not match the contract'),
      );

      final result = await repository.writeUserMode(FeedMode.nonPersonalized);

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
      verifyNever(() => storage.delete(key: any(named: 'key')));
    });

    test('the settings slice reads feed_mode and keeps unknown keys', () {
      final response = UserSettingsResponse.fromJson(const {
        'feed_mode': 'personalized',
        'interface_language': 'ru',
      });

      expect(response.feedMode, 'personalized');
      expect(
        const UserSettingsUpdateRequest(feedMode: 'non_personalized').toJson(),
        {'feed_mode': 'non_personalized'},
      );
    });
  });

  group('use cases', () {
    late _MockModes modes;
    late _MockTokens tokens;
    late _MockAnalyticsProvider analytics;

    setUp(() {
      modes = _MockModes();
      tokens = _MockTokens();
      analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
    });

    void signedIn({required bool value}) => when(
      () => tokens.isSignedIn(),
    ).thenAnswer((_) async => Right(value));

    test('load: a guest reads the device, a user the server', () async {
      when(
        () => modes.readGuestMode(),
      ).thenAnswer((_) async => const Right(FeedMode.nonPersonalized));
      when(
        () => modes.readUserMode(),
      ).thenAnswer((_) async => const Right(FeedMode.personalized));
      final useCase = LoadFeedModeUseCase(modes, tokens);

      signedIn(value: false);
      expect(
        await useCase(const NoParams()),
        const Right<Failure, FeedMode>(FeedMode.nonPersonalized),
      );
      verifyNever(() => modes.readUserMode());

      signedIn(value: true);
      expect(
        await useCase(const NoParams()),
        const Right<Failure, FeedMode>(FeedMode.personalized),
      );
    });

    test('load: a failed server read is returned and tracked', () async {
      signedIn(value: true);
      when(() => modes.readUserMode()).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await LoadFeedModeUseCase(modes, tokens)(
        const NoParams(),
      );

      expect(result.isLeft(), isTrue);
      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'feed_mode_usecase_failure');
    });

    test('load: a throwing collaborator becomes an UnknownFailure', () async {
      when(() => tokens.isSignedIn())
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await LoadFeedModeUseCase(modes, tokens)(
        const NoParams(),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
    });

    test('set: a guest saves on the device, a user on the server', () async {
      when(
        () => modes.writeGuestMode(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => modes.writeUserMode(any()),
      ).thenAnswer((_) async => const Right(unit));
      final useCase = SetFeedModeUseCase(modes, tokens);

      signedIn(value: false);
      await useCase(FeedMode.nonPersonalized);
      verify(() => modes.writeGuestMode(FeedMode.nonPersonalized)).called(1);
      verifyNever(() => modes.writeUserMode(any()));

      signedIn(value: true);
      await useCase(FeedMode.personalized);
      verify(() => modes.writeUserMode(FeedMode.personalized)).called(1);
    });

    test('set: a failure is returned and tracked once', () async {
      signedIn(value: true);
      when(() => modes.writeUserMode(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await SetFeedModeUseCase(modes, tokens)(
        FeedMode.nonPersonalized,
      );

      expect(result.isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('FeedModeBloc and switch', () {
    late _MockLoad load;
    late _MockSet set;

    setUp(() {
      load = _MockLoad();
      set = _MockSet();
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Right(FeedMode.personalized));
      when(() => set(any())).thenAnswer((_) async => const Right(unit));
    });

    FeedModeBloc build() {
      final bloc = FeedModeBloc(load, set);
      addTearDown(bloc.close);
      return bloc;
    }

    test('start shows the stored mode', () async {
      when(
        () => load(any()),
      ).thenAnswer((_) async => const Right(FeedMode.nonPersonalized));
      final bloc = build()..add(const FeedModeEvent.started());

      await bloc.stream.firstWhere((s) => s.mode == FeedMode.nonPersonalized);
    });

    test('a failed read leaves the default', () async {
      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      final bloc = build()..add(const FeedModeEvent.started());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.mode, FeedMode.personalized);
    });

    test('a saved change shows at once and counts as applied', () async {
      final bloc = build();
      final states = <FeedModeState>[];
      bloc.stream.listen(states.add);

      bloc.add(const FeedModeEvent.toggled(nonPersonalized: true));
      await bloc.stream.firstWhere((s) => s.appliedSerial == 1);

      expect(states.first.mode, FeedMode.nonPersonalized);
      expect(states.first.saving, isTrue);
      expect(bloc.state.saving, isFalse);
      expect(bloc.state.failure, isNull);
      verify(() => set(FeedMode.nonPersonalized)).called(1);
    });

    test('a failed save restores the mode and reports the failure', () async {
      when(() => set(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      final bloc = build()
        ..add(const FeedModeEvent.toggled(nonPersonalized: true));
      await bloc.stream.firstWhere((s) => s.failureSerial == 1);

      expect(bloc.state.mode, FeedMode.personalized);
      expect(bloc.state.saving, isFalse);
      expect(bloc.state.failure, isA<NoConnectionFailure>());
      expect(bloc.state.appliedSerial, 0);
    });

    test('a toggle to the current mode saves nothing', () async {
      final bloc = build()
        ..add(const FeedModeEvent.toggled(nonPersonalized: false));
      await Future<void>.delayed(Duration.zero);

      verifyNever(() => set(any()));
      expect(bloc.state.saving, isFalse);
    });

    Future<FeedModeBloc> pump(
      WidgetTester tester,
      VoidCallback onApplied,
    ) async {
      final bloc = FeedModeBloc(load, set)..add(const FeedModeEvent.started());
      addTearDown(() => unawaited(bloc.close()));
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            theme: KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientFeedLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientFeedLocalizations.supportedLocales,
            home: Scaffold(body: FeedModeSwitch(onApplied: onApplied)),
          ),
        ),
      );
      await tester.pump();
      return bloc;
    }

    testWidgets('turning it on saves and asks the feed to reload', (
      tester,
    ) async {
      var applied = 0;
      await pump(tester, () => applied++);
      expect(find.text('Non-personalized feed'), findsOneWidget);

      await tester.tap(find.byType(KezinSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      verify(() => set(FeedMode.nonPersonalized)).called(1);
      expect(applied, 1);
      expect(
        tester.widget<KezinSwitch>(find.byType(KezinSwitch)).selected,
        isTrue,
      );
    });

    testWidgets('a failed save puts the switch back', (
      tester,
    ) async {
      when(() => set(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      var applied = 0;
      await pump(tester, () => applied++);

      await tester.tap(find.byType(KezinSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(applied, 0);
      expect(
        tester.widget<KezinSwitch>(find.byType(KezinSwitch)).selected,
        isFalse,
      );
    });
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
