import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/location/data/repositories/device_location_repository_impl.dart';
import 'package:client_feed/src/common/location/data/repositories/near_you_preferences_repository_impl.dart';
import 'package:client_feed/src/common/location/data/services/location_platform.dart';
import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:client_feed/src/common/location/domain/usecases/accept_near_you_explanation_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/name_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/read_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/resolve_near_you_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/save_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_prompt_listener.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_settings_banner.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

const _d1 = NearYouDistrict(id: 'd1', name: 'Medeu');
const _d2 = NearYouDistrict(id: 'd2', name: 'Alatau');

class _MockLocation extends Mock implements DeviceLocationRepository {}

class _MockPreferences extends Mock implements NearYouPreferencesRepository {}

class _MockDistricts extends Mock implements DistrictsRepository {}

class _MockPlatform extends Mock implements LocationPlatform {}

class _MockStorage extends Mock implements LocalStorage {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

final almaty = ApproximateLocation.rounded(latitude: 43.24, longitude: 76.95);

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(_d1);
    registerFallbackValue(const NoParams());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(Duration.zero);
  });

  group('ApproximateLocation', () {
    test('rounds to 2 decimals', () {
      final point = ApproximateLocation.rounded(
        latitude: 43.236392,
        longitude: 76.945728,
      );
      expect(point.latitude, 43.24);
      expect(point.longitude, 76.95);
    });
  });

  group('use cases', () {
    late _MockLocation location;
    late _MockPreferences preferences;
    late ResolveNearYouUseCase resolve;

    setUp(() {
      location = _MockLocation();
      preferences = _MockPreferences();
      final analytics = _MockAnalyticsProvider();
      when(() => analytics.track(any())).thenAnswer((_) async {});
      Analytics.initialize([analytics]);
      addTearDown(() => Analytics.initialize([]));
      resolve = ResolveNearYouUseCase(location, preferences);
      when(() => preferences.wasExplained())
          .thenAnswer((_) async => const Right(false));
      when(() => preferences.markExplained())
          .thenAnswer((_) async => const Right(unit));
      when(location.current).thenAnswer((_) async => Right(almaty));
    });

    Future<NearYouOutcome> run({required bool interactive}) async =>
        (await resolve(
          ResolveNearYouParams(interactive: interactive),
        )).getOrElse(() => const NearYouIdle());

    test('a silent check never shows the system dialog', () async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.askable));

      expect(await run(interactive: false), const NearYouIdle());
      verifyNever(location.request);
    });

    test('a first use shows the explanation before any dialog', () async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.askable));

      expect(await run(interactive: true), const NearYouNeedsExplanation());
      verifyNever(location.request);
    });

    test('after the explanation the system dialog is shown directly', () async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.askable));
      when(() => preferences.wasExplained())
          .thenAnswer((_) async => const Right(true));
      when(
        location.request,
      ).thenAnswer(
        (_) async => const Right(DeviceLocationPermission.deniedForever),
      );

      expect(await run(interactive: true), const NearYouNeedsSettings());
    });

    test('an allowed permission reads the position, silently too', () async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.granted));

      expect(await run(interactive: false), NearYouLocated(almaty));
      expect(await run(interactive: true), NearYouLocated(almaty));
    });

    test('denied permanently asks for the settings', () async {
      when(
        location.permission,
      ).thenAnswer(
        (_) async => const Right(DeviceLocationPermission.deniedForever),
      );

      expect(await run(interactive: true), const NearYouNeedsSettings());
      expect(await run(interactive: false), const NearYouNeedsSettings());
    });

    test('a service that is off needs a district only when used', () async {
      when(
        location.permission,
      ).thenAnswer(
        (_) async => const Right(DeviceLocationPermission.serviceOff),
      );

      expect(await run(interactive: true), const NearYouNeedsDistrict());
      expect(await run(interactive: false), const NearYouIdle());
    });

    test('a position that cannot be read needs a district', () async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.granted));
      when(location.current).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );

      expect(await run(interactive: true), const NearYouNeedsDistrict());
    });

    test('"Allow" remembers the explanation and shows the dialog', () async {
      when(
        location.request,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.granted));
      final accept = AcceptNearYouExplanationUseCase(location, preferences);

      final result = await accept(const NoParams());

      expect(
        result,
        Right<Failure, NearYouOutcome>(NearYouLocated(almaty)),
      );
      verify(() => preferences.markExplained()).called(1);
    });

    test('"Allow" then a denial needs a district', () async {
      when(
        location.request,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.askable));
      final accept = AcceptNearYouExplanationUseCase(location, preferences);

      expect(
        await accept(const NoParams()),
        const Right<Failure, NearYouOutcome>(NearYouNeedsDistrict()),
      );
    });

    test('the district is read and saved on the device', () async {
      when(preferences.readDistrict).thenAnswer((_) async => const Right(_d1));
      when(() => preferences.saveDistrict(_d2))
          .thenAnswer((_) async => const Right(unit));

      expect(
        await ReadNearYouDistrictUseCase(preferences)(const NoParams()),
        const Right<Failure, NearYouDistrict?>(_d1),
      );
      expect(
        (await SaveNearYouDistrictUseCase(preferences)(_d2)).isRight(),
        isTrue,
      );
      verify(() => preferences.saveDistrict(_d2)).called(1);
    });

    test('unreadable storage reads as no district', () async {
      when(preferences.readDistrict).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );

      expect(
        await ReadNearYouDistrictUseCase(preferences)(const NoParams()),
        const Right<Failure, NearYouDistrict?>(null),
      );
    });

    test('the settings open through the repository', () async {
      when(location.openSettings).thenAnswer((_) async => const Right(unit));

      final result = await OpenLocationSettingsUseCase(location)(
        const NoParams(),
      );

      expect(result.isRight(), isTrue);
      verify(location.openSettings).called(1);
    });
  });

  group('repositories', () {
    test('the position is rounded and a failed read is a failure', () async {
      final platform = _MockPlatform();
      final repository = DeviceLocationRepositoryImpl(platform);
      when(() => platform.read(timeout: any(named: 'timeout'))).thenAnswer(
        (_) async => (latitude: 43.236392, longitude: 76.945728),
      );

      expect(
        await repository.current(),
        Right<Failure, ApproximateLocation>(almaty),
      );

      when(() => platform.read(timeout: any(named: 'timeout'))).thenAnswer(
        (_) async => throw TimeoutException('slow'),
      );
      expect((await repository.current()).isLeft(), isTrue);
    });

    test('only the explanation flag and the district are stored', () async {
      final storage = _MockStorage();
      final repository = NearYouPreferencesRepositoryImpl(storage);
      final written = <String, String>{};
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((invocation) async {
        written[invocation.namedArguments[#key] as String] =
            invocation.namedArguments[#value] as String;
      });
      when(() => storage.read(key: any(named: 'key'))).thenAnswer(
        (invocation) async => written[invocation.namedArguments[#key]],
      );

      expect(
        await repository.wasExplained(),
        const Right<Failure, bool>(false),
      );
      await repository.markExplained();
      await repository.saveDistrict(_d1);

      expect(await repository.wasExplained(), const Right<Failure, bool>(true));
      expect(
        await repository.readDistrict(),
        const Right<Failure, NearYouDistrict?>(_d1),
      );
      expect(
        written.keys,
        unorderedEquals([
          'near_you_explained',
          'near_you_district_id',
          'near_you_district_name',
        ]),
      );
    });

    test('a storage error is a failure', () async {
      final storage = _MockStorage();
      final repository = NearYouPreferencesRepositoryImpl(storage);
      when(
        () => storage.read(key: any(named: 'key')),
      ).thenThrow(StateError('x'));

      expect((await repository.readDistrict()).isLeft(), isTrue);
      expect((await repository.wasExplained()).isLeft(), isTrue);
    });
  });

  group('NearYouBloc', () {
    late _MockLocation location;
    late _MockPreferences preferences;
    late _MockDistricts districts;
    late NearYouBloc bloc;
    var permission = DeviceLocationPermission.askable;
    var explained = false;
    var requestResult = DeviceLocationPermission.granted;

    setUp(() {
      location = _MockLocation();
      preferences = _MockPreferences();
      districts = _MockDistricts();
      permission = DeviceLocationPermission.askable;
      explained = false;
      requestResult = DeviceLocationPermission.granted;
      when(location.permission).thenAnswer((_) async => Right(permission));
      when(location.request)
          .thenAnswer((_) async => Right(permission = requestResult));
      when(location.current).thenAnswer((_) async => Right(almaty));
      when(location.openSettings).thenAnswer((_) async => const Right(unit));
      when(preferences.wasExplained).thenAnswer((_) async => Right(explained));
      when(preferences.markExplained).thenAnswer((_) async {
        explained = true;
        return const Right(unit);
      });
      when(preferences.readDistrict).thenAnswer(
        (_) async => const Right<Failure, NearYouDistrict?>(null),
      );
      when(() => preferences.saveDistrict(any()))
          .thenAnswer((_) async => const Right(unit));
      bloc = NearYouBloc(
        ResolveNearYouUseCase(location, preferences),
        AcceptNearYouExplanationUseCase(location, preferences),
        ReadNearYouDistrictUseCase(preferences),
        SaveNearYouDistrictUseCase(preferences),
        OpenLocationSettingsUseCase(location),
        NameNearYouDistrictUseCase(districts, preferences),
      );
      addTearDown(() => unawaited(bloc.close()));
    });

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    group('the interface language changed (BRQ-14 AC2)', () {
      const russian = NearYouDistrict(id: 'd1', name: 'Медеу');
      const change = NearYouEvent.languageChanged(
        cityId: 'city-1',
        languageCode: 'ru',
      );

      void answer(Either<Failure, List<NearYouDistrict>> result) => when(
        () => districts.list(cityId: 'city-1', languageCode: 'ru'),
      ).thenAnswer((_) async => result);

      test('the chosen district is named and kept in it', () async {
        answer(const Right([_d2, russian]));
        bloc.add(const NearYouEvent.districtPicked(_d1));
        await settle();

        bloc.add(change);
        await settle();

        expect(bloc.state.district, russian);
        verify(() => preferences.saveDistrict(russian)).called(1);
      });

      test('a district not listed, or no answer, keeps its name', () async {
        bloc.add(const NearYouEvent.districtPicked(_d1));
        await settle();
        for (final result in <Either<Failure, List<NearYouDistrict>>>[
          const Right([_d2]),
          const Left(NoConnectionFailure(source: 'test')),
        ]) {
          answer(result);
          bloc.add(change);
          await settle();
          expect(bloc.state.district, _d1);
        }
      });

      test('without a district nothing is asked', () async {
        bloc.add(change);
        await settle();

        verifyZeroInteractions(districts);
      });
    });

    test('start with a never-asked permission changes nothing', () async {
      bloc.add(const NearYouEvent.started());
      await settle();

      expect(bloc.state.selection, const NearYouNothing());
      expect(bloc.state.prompt, NearYouPrompt.none);
      verifyNever(location.request);
    });

    test('first tap asks for the explanation, Allow locates', () async {
      bloc.add(const NearYouEvent.tapped());
      await settle();
      expect(bloc.state.prompt, NearYouPrompt.explanation);

      bloc.add(const NearYouEvent.explanationAccepted());
      await settle();
      expect(bloc.state.selection, NearYouPoint(almaty));
      expect(bloc.state.prompt, NearYouPrompt.none);
    });

    test('"Not now" closes the explanation and nothing else', () async {
      bloc.add(const NearYouEvent.tapped());
      await settle();
      bloc.add(const NearYouEvent.explanationDismissed());
      await settle();

      expect(bloc.state.prompt, NearYouPrompt.none);
      expect(bloc.state.selection, const NearYouNothing());
      verifyNever(location.request);
    });

    test('a denial opens the picker; the choice is used and stored', () async {
      requestResult = DeviceLocationPermission.askable;
      bloc.add(const NearYouEvent.tapped());
      await settle();
      bloc.add(const NearYouEvent.explanationAccepted());
      await settle();
      expect(bloc.state.prompt, NearYouPrompt.districtPicker);

      bloc.add(const NearYouEvent.districtPicked(_d1));
      await settle();

      expect(bloc.state.selection, const NearYouInDistrict('d1'));
      expect(bloc.state.prompt, NearYouPrompt.none);
      verify(() => preferences.saveDistrict(_d1)).called(1);
    });

    test(
      'denied permanently shows the banner and keeps the district',
      () async {
        when(preferences.readDistrict)
            .thenAnswer((_) async => const Right(_d1));
        permission = DeviceLocationPermission.deniedForever;

        bloc.add(const NearYouEvent.started());
        await settle();
        bloc.add(const NearYouEvent.tapped());
        await settle();

        expect(bloc.state.settingsNeeded, isTrue);
        expect(bloc.state.selection, const NearYouInDistrict('d1'));
        expect(bloc.state.prompt, NearYouPrompt.none);
      },
    );

    test('denied permanently without a district opens the picker', () async {
      permission = DeviceLocationPermission.deniedForever;

      bloc.add(const NearYouEvent.tapped());
      await settle();

      expect(bloc.state.settingsNeeded, isTrue);
      expect(bloc.state.prompt, NearYouPrompt.districtPicker);
    });

    test('returning from the settings reads the permission silently', () async {
      permission = DeviceLocationPermission.deniedForever;
      bloc.add(const NearYouEvent.tapped());
      await settle();
      expect(bloc.state.settingsNeeded, isTrue);

      permission = DeviceLocationPermission.granted;
      bloc.add(const NearYouEvent.resumed());
      await settle();

      expect(bloc.state.settingsNeeded, isFalse);
      expect(bloc.state.selection, NearYouPoint(almaty));
    });

    test('a revoked permission drops the point without a prompt', () async {
      permission = DeviceLocationPermission.granted;
      when(preferences.readDistrict).thenAnswer((_) async => const Right(_d1));
      bloc.add(const NearYouEvent.started());
      await settle();
      expect(bloc.state.selection, NearYouPoint(almaty));

      permission = DeviceLocationPermission.askable;
      bloc.add(const NearYouEvent.resumed());
      await settle();

      expect(bloc.state.selection, const NearYouInDistrict('d1'));
      expect(bloc.state.prompt, NearYouPrompt.none);
      verifyNever(location.request);
    });

    test('Open settings goes through the repository', () async {
      bloc.add(const NearYouEvent.settingsRequested());
      await settle();

      verify(location.openSettings).called(1);
    });

    test('a second tap while one runs is dropped', () async {
      when(location.permission).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Right(DeviceLocationPermission.granted);
      });

      bloc
        ..add(const NearYouEvent.tapped())
        ..add(const NearYouEvent.tapped());
      await Future<void>.delayed(const Duration(milliseconds: 80));

      verify(location.permission).called(1);
    });
  });

  group('widgets', () {
    late _MockLocation location;
    late _MockPreferences preferences;
    late _MockDistricts districts;
    late NearYouBloc bloc;

    setUp(() {
      location = _MockLocation();
      preferences = _MockPreferences();
      districts = _MockDistricts();
      when(
        location.permission,
      ).thenAnswer(
        (_) async => const Right(DeviceLocationPermission.deniedForever),
      );
      when(location.openSettings).thenAnswer((_) async => const Right(unit));
      when(preferences.wasExplained)
          .thenAnswer((_) async => const Right(false));
      when(preferences.readDistrict).thenAnswer((_) async => const Right(_d1));
      bloc = NearYouBloc(
        ResolveNearYouUseCase(location, preferences),
        AcceptNearYouExplanationUseCase(location, preferences),
        ReadNearYouDistrictUseCase(preferences),
        SaveNearYouDistrictUseCase(preferences),
        OpenLocationSettingsUseCase(location),
        NameNearYouDistrictUseCase(districts, preferences),
      );
      addTearDown(() => unawaited(bloc.close()));
    });

    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientFeedLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientFeedLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<NearYouBloc>.value(value: bloc, child: child),
          ),
        ),
      );
    }

    testWidgets('the banner shows only while denied permanently', (
      tester,
    ) async {
      await pump(tester, const NearYouSettingsBanner());
      expect(find.text('Open settings'), findsNothing);

      bloc.add(const NearYouEvent.tapped());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();

      expect(find.text('Location is off for the app'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      verify(location.openSettings).called(1);
    });

    testWidgets('the first tap shows the explanation, "Not now" closes it', (
      tester,
    ) async {
      when(
        location.permission,
      ).thenAnswer((_) async => const Right(DeviceLocationPermission.askable));
      await pump(
        tester,
        NearYouPromptListener(
          cityId: 'city',
          createPickerBloc: () => throw StateError('not used'),
          child: const SizedBox.shrink(),
        ),
      );

      bloc.add(const NearYouEvent.tapped());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Show events near you?'), findsOneWidget);
      expect(find.textContaining('not stored'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Show events near you?'), findsNothing);
      verifyNever(location.request);
    });
  });

  test('NearYouDistrict compares by value', () {
    expect(
      const NearYouDistrict(id: 'a', name: 'A'),
      const NearYouDistrict(id: 'a', name: 'A'),
    );
  });
}
