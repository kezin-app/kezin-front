import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/presentation/screens/user_profile_screen.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockUserProfileBloc extends Mock implements UserProfileBloc {}

class _MockOwnProfileBloc extends Mock implements OwnProfileBloc {}

class _MockProfilePhotosBloc extends Mock implements ProfilePhotosBloc {}

class _MockCommercialBloc extends Mock implements CommercialBloc {}

class _MockSummaryBloc extends Mock implements RequestsSummaryBloc {}

_MockSummaryBloc _summaryBloc() {
  final bloc = _MockSummaryBloc();
  when(() => bloc.state).thenReturn(const RequestsSummaryState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

_MockCommercialBloc _commercialBloc() {
  final bloc = _MockCommercialBloc();
  when(() => bloc.state).thenReturn(const CommercialState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

_MockProfilePhotosBloc _photosBloc() {
  final bloc = _MockProfilePhotosBloc();
  when(() => bloc.state).thenReturn(const ProfilePhotosState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

class _MockCoreNavigationBloc extends Mock implements CoreNavigationBloc {}

class _MockGetOwnProfileUseCase extends Mock implements GetOwnProfileUseCase {}

const _loaded = OwnProfile(
  displayName: 'Aida Nur',
  interests: ['Hiking'],
  languages: ['ru'],
  city: 'Almaty',
  monthsOnPlatform: 3,
  isCommercial: false,
  eventsCreated: 0,
  eventsAttended: 0,
  reliability: OwnReliability(confirmationsCounted: 0),
);

Future<void> _pumpScreen(
  WidgetTester tester, {
  required Widget Function(BuildContext) screen,
  required List<BlocProvider> providers,
}) async {
  tester.view.physicalSize = const Size(600, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
      supportedLocales: AppLocalizationConfig.supportedLocales,
      home: MultiBlocProvider(
        providers: providers,
        child: Builder(builder: screen),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

_MockCoreNavigationBloc _navigationBloc() {
  final bloc = _MockCoreNavigationBloc();
  when(() => bloc.state).thenReturn(const CoreNavigationState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  when(() => bloc.add(any())).thenReturn(null);
  return bloc;
}

_MockUserProfileBloc _userProfileBloc() {
  final bloc = _MockUserProfileBloc();
  when(() => bloc.state).thenReturn(const UserProfileState());
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return bloc;
}

void main() {
  usePackageAssets();

  testWidgets('re-tapping the Profile tab scrolls the profile to its top', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockUserProfileBloc();
    when(() => bloc.state).thenReturn(const UserProfileState());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(bloc.close).thenAnswer((_) async {});
    final ownProfile = _MockOwnProfileBloc();
    // The loading state animates for ever, so the test shows the offline one.
    when(() => ownProfile.state).thenReturn(
      const OwnProfileState(
        status: StateStatus.error(NoConnectionFailure(source: 'test')),
      ),
    );
    when(() => ownProfile.stream).thenAnswer((_) => const Stream.empty());
    when(ownProfile.close).thenAnswer((_) async {});
    final reselection = MainTabReselection();
    addTearDown(reselection.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        home: MainTabReselectionScope(
          reselection: reselection,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<UserProfileBloc>.value(value: bloc),
              BlocProvider<OwnProfileBloc>.value(value: ownProfile),
              BlocProvider<ProfilePhotosBloc>.value(value: _photosBloc()),
              BlocProvider<CommercialBloc>.value(value: _commercialBloc()),
              BlocProvider<RequestsSummaryBloc>.value(value: _summaryBloc()),
            ],
            child: const UserProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(position.pixels, greaterThan(0));

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(position.pixels, 0);
  });

  group('loaded profile', () {
    testWidgets('Edit and Settings push their routes', (tester) async {
      registerFallbackValue(const CoreNavigationEvent.loggedOut());
      final navigation = _navigationBloc();
      final own = _MockOwnProfileBloc();
      when(() => own.state).thenReturn(
        const OwnProfileState(status: StateStatus.success(), profile: _loaded),
      );
      when(() => own.stream).thenAnswer((_) => const Stream.empty());
      when(own.close).thenAnswer((_) async {});

      await _pumpScreen(
        tester,
        screen: (_) => const UserProfileScreen(),
        providers: [
          BlocProvider<UserProfileBloc>.value(value: _userProfileBloc()),
          BlocProvider<OwnProfileBloc>.value(value: own),
          BlocProvider<ProfilePhotosBloc>.value(value: _photosBloc()),
          BlocProvider<CommercialBloc>.value(value: _commercialBloc()),
          BlocProvider<RequestsSummaryBloc>.value(value: _summaryBloc()),
          BlocProvider<CoreNavigationBloc>.value(value: navigation),
        ],
      );

      await tester.tap(find.text('Edit'));
      await tester.tap(find.bySemanticsLabel('Settings').first);

      verify(
        () => navigation.add(
          const CoreNavigationEvent.push(ProfileEditorRoute()),
        ),
      ).called(1);
      verify(
        () => navigation.add(const CoreNavigationEvent.push(SettingsRoute())),
      ).called(1);
    });

    testWidgets('wrappedRoute builds the bloc from DI and starts it', (
      tester,
    ) async {
      final useCase = _MockGetOwnProfileUseCase();
      registerFallbackValue(const NoParams());
      when(() => useCase(any()))
          .thenAnswer((_) async => const Right<Failure, OwnProfile>(_loaded));
      GetIt.instance.registerFactory<OwnProfileBloc>(
        () => OwnProfileBloc(useCase, OwnProfileChanges()),
      );
      GetIt.instance.registerFactory<ProfilePhotosBloc>(_photosBloc);
      GetIt.instance.registerFactory<CommercialBloc>(_commercialBloc);
      GetIt.instance.registerFactory<RequestsSummaryBloc>(_summaryBloc);
      addTearDown(GetIt.instance.reset);

      await _pumpScreen(
        tester,
        screen: (context) => const UserProfileScreen().wrappedRoute(context),
        providers: [
          BlocProvider<UserProfileBloc>.value(value: _userProfileBloc()),
          BlocProvider<CoreNavigationBloc>.value(value: _navigationBloc()),
        ],
      );

      verify(() => useCase(any())).called(1);
      expect(find.text('Aida Nur'), findsOneWidget);
    });
  });
}
