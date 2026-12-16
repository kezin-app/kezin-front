import 'dart:async';

import 'package:brand/brand_config.dart';
import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/features/onboarding/domain/entities/onboarding_data.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/finish_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/load_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/presentation/blocs/onboarding/onboarding_bloc.dart';
import 'package:client_feed/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockStore extends Mock implements GuestChoicesStore {}

class _MockLoad extends Mock implements LoadOnboardingUseCase {}

class _MockFinish extends Mock implements FinishOnboardingUseCase {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

const almaty = CatalogCity(
  id: 'city-almaty',
  slug: 'almaty',
  name: 'Almaty',
  isDefault: true,
);
const astana = CatalogCity(
  id: 'city-astana',
  slug: 'astana',
  name: 'Astana',
  isDefault: false,
);
const running = CatalogCategory(
  id: 'cat-run',
  slug: 'running',
  name: 'Running',
  position: 2,
);
const board = CatalogCategory(
  id: 'cat-board',
  slug: 'board',
  name: 'Board games',
  position: 1,
);

const data = OnboardingData(
  cities: [almaty, astana],
  categories: [board, running],
  defaultCityId: 'city-almaty',
  saved: GuestChoices(),
);

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const GuestChoices());
    registerFallbackValue(const NoParams());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  group('use cases', () {
    late _MockCatalogs catalogs;
    late _MockStore store;

    setUp(() {
      catalogs = _MockCatalogs();
      store = _MockStore();
      final analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      when(
        () => catalogs.cities(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([almaty, astana]));
      when(
        () => catalogs.categories(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([running, board]));
      when(store.read).thenAnswer((_) async => const Right(GuestChoices()));
      when(() => store.finish(any()))
          .thenAnswer((_) async => const Right(unit));
    });

    tearDown(() => Analytics.initialize([]));

    test(
      'the first launch shows the onboarding, a done one does not',
      () async {
        when(store.isOnboardingDone)
            .thenAnswer((_) async => const Right(false));
        expect(
          (await ShouldShowOnboardingUseCase(store)(const NoParams()))
              .toOption()
              .toNullable(),
          isTrue,
        );
        when(store.isOnboardingDone).thenAnswer((_) async => const Right(true));
        expect(
          (await ShouldShowOnboardingUseCase(store)(const NoParams()))
              .toOption()
              .toNullable(),
          isFalse,
        );
      },
    );

    test('broken storage never traps the user in the onboarding', () async {
      when(store.isOnboardingDone)
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final due = await ShouldShowOnboardingUseCase(store)(const NoParams());

      expect(due.toOption().toNullable(), isFalse);
    });

    test(
      'loading gives the cities, interests in order, Almaty default',
      () async {
        final loaded = (await LoadOnboardingUseCase(catalogs, store)('kk'))
            .toOption()
            .toNullable();

        expect(loaded?.defaultCityId, 'city-almaty');
        expect(loaded?.categories, [board, running]);
        verify(() => catalogs.cities(languageCode: 'kk')).called(1);
      },
    );

    test('a catalog failure is a failure; no city is invalid', () async {
      when(
        () => catalogs.cities(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      expect(
        (await LoadOnboardingUseCase(catalogs, store)('en')).isLeft(),
        isTrue,
      );

      when(
        () => catalogs.cities(languageCode: any(named: 'languageCode')),
      ).thenAnswer((_) async => const Right([]));
      final failure = (await LoadOnboardingUseCase(catalogs, store)('en'))
          .swap()
          .toOption()
          .toNullable();
      expect(failure, isA<InvalidResponseFailure>());
    });

    test('Continue stores the choices on the device only', () async {
      const choices = GuestChoices(
        cityId: 'city-astana',
        interestIds: ['cat-run'],
      );

      final result = await FinishOnboardingUseCase(store)(choices);

      expect(result.isRight(), isTrue);
      verify(() => store.finish(choices)).called(1);
    });

    test('Skip stores nothing but is done (A1)', () async {
      await FinishOnboardingUseCase(store)(null);
      await FinishOnboardingUseCase(store)(const GuestChoices());

      verify(() => store.finish(null)).called(2);
    });

    test('a storage failure is a failure', () async {
      when(() => store.finish(any()))
          .thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      expect((await FinishOnboardingUseCase(store)(null)).isLeft(), isTrue);
    });
  });

  group('OnboardingBloc', () {
    late _MockLoad load;
    late _MockFinish finish;
    late OnboardingBloc bloc;

    setUp(() {
      load = _MockLoad();
      finish = _MockFinish();
      when(() => load(any())).thenAnswer((_) async => const Right(data));
      when(() => finish(any())).thenAnswer((_) async => const Right(unit));
      bloc = OnboardingBloc(load, finish);
    });

    tearDown(() => bloc.close());

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    Future<void> opened() async {
      bloc.add(const OnboardingEvent.started(languageCode: 'en'));
      await settle();
    }

    test('opens on Almaty with no interests', () async {
      await opened();

      expect(bloc.state.cityId, 'city-almaty');
      expect(bloc.state.interestIds, isEmpty);
    });

    test(
      'earlier choices come back selected when the catalog has them',
      () async {
        when(() => load(any())).thenAnswer(
          (_) async => const Right(
            OnboardingData(
              cities: [almaty, astana],
              categories: [board, running],
              defaultCityId: 'city-almaty',
              saved: GuestChoices(
                cityId: 'city-astana',
                interestIds: ['cat-run', 'gone'],
              ),
            ),
          ),
        );

        await opened();

        expect(bloc.state.cityId, 'city-astana');
        expect(bloc.state.interestIds, ['cat-run']);
      },
    );

    test('Continue finishes with the city and interests on screen', () async {
      await opened();
      bloc
        ..add(const OnboardingEvent.cityChanged('city-astana'))
        ..add(
          const OnboardingEvent.interestToggled(id: 'cat-run', selected: true),
        )
        ..add(
          const OnboardingEvent.interestToggled(
            id: 'cat-board',
            selected: true,
          ),
        )
        ..add(
          const OnboardingEvent.interestToggled(
            id: 'cat-board',
            selected: false,
          ),
        )
        ..add(const OnboardingEvent.continued());
      await settle();
      await settle();

      expect(bloc.state.finishStatus, isA<SuccessStateStatus>());
      verify(
        () => finish(
          const GuestChoices(cityId: 'city-astana', interestIds: ['cat-run']),
        ),
      ).called(1);
    });

    test('Skip finishes with no choices', () async {
      await opened();

      bloc.add(const OnboardingEvent.skipped());
      await settle();

      verify(() => finish(null)).called(1);
      expect(bloc.state.finishStatus, isA<SuccessStateStatus>());
    });

    test('a failed load can be retried', () async {
      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await opened();
      expect(bloc.state.status, isA<ErrorStateStatus>());

      when(() => load(any())).thenAnswer((_) async => const Right(data));
      await opened();
      expect(bloc.state.data, data);
    });

    test('a second Continue while saving is dropped', () async {
      when(() => finish(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Right(unit);
      });
      await opened();

      bloc
        ..add(const OnboardingEvent.continued())
        ..add(const OnboardingEvent.continued());
      await Future<void>.delayed(const Duration(milliseconds: 60));

      verify(() => finish(any())).called(1);
    });
  });

  group('OnboardingScreen', () {
    late _MockLoad load;
    late _MockFinish finish;
    late OnboardingBloc bloc;

    setUp(() {
      load = _MockLoad();
      finish = _MockFinish();
      when(() => load(any())).thenAnswer((_) async => const Right(data));
      when(() => finish(any())).thenAnswer((_) async => const Right(unit));
      bloc = OnboardingBloc(load, finish);
    });

    Future<void> pump(WidgetTester tester, {String locale = 'en'}) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => unawaited(bloc.close()));
      bloc.add(OnboardingEvent.started(languageCode: locale));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientFeedLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientFeedLocalizations.supportedLocales,
          home: BlocProvider<OnboardingBloc>.value(
            value: bloc,
            child: const OnboardingScreen(),
          ),
        ),
      );
      // The real bloc loads in real time; then the screen draws it.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('offers the city, the interests and Skip; no location asked', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Welcome to ${BrandConfig.appName}'), findsOneWidget);
      expect(find.text('Almaty'), findsOneWidget);
      expect(find.text('Board games'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.textContaining('location'), findsNothing);
    });

    testWidgets('an interest chip toggles', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Running'));
      await tester.pump();

      expect(bloc.state.interestIds, ['cat-run']);
    });

    testWidgets('a catalog that cannot load still offers Retry and Skip', (
      tester,
    ) async {
      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await pump(tester);

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('Retry keeps the error on screen with its button loading', (
      tester,
    ) async {
      when(() => load(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await pump(tester);

      final reload = Completer<Either<Failure, OnboardingData>>();
      when(() => load(any())).thenAnswer((_) => reload.future);
      await tester.tap(find.text('Try again'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();

      expect(find.text('No connection'), findsOneWidget);
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Try again'))
            .loading,
        isTrue,
      );

      reload.complete(const Right(data));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('ru and kk are complete', (tester) async {
      for (final (locale, title) in [
        ('ru', 'Добро пожаловать в приложение ${BrandConfig.appName}'),
        ('kk', '${BrandConfig.appName} қолданбасына қош келдіңіз'),
      ]) {
        bloc = OnboardingBloc(load, finish);
        await pump(tester, locale: locale);
        expect(find.text(title), findsOneWidget);
      }
    });
  });
}
