import 'dart:async';

import 'package:auto_route/auto_route.dart';

import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/observers/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/common/presentation/screens/user_profile_screen.dart';
import 'package:client_app/src/common/presentation/widgets/client_main_navigation_bar.dart';
import 'package:client_app/src/common/presentation/widgets/guest_tab_wall.dart';
// The phone step's and the registration's blocs are internal to
// client_auth; the test provides mocks of them the way the app's DI does.
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_provider/auth_provider_bloc.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockUserBloc extends Mock implements UserBloc {}

class _MockAuthPhoneBloc extends Mock implements AuthPhoneBloc {}

class _MockAuthProviderBloc extends Mock implements AuthProviderBloc {}

class _MockRegistrationBloc extends Mock implements RegistrationBloc {}

const _guest = UserState(status: StateStatus.success());

final _signedIn = UserState(
  user: User(
    id: 'user-1',
    email: 'user@example.com',
    role: UserRole.user,
    status: UserStatus.active,
    isVerified: true,
    createdAt: DateTime.utc(2026),
    isUserDataUploaded: true,
  ),
  status: const StateStatus.success(),
);

void main() {
  usePackageAssets();

  late _MockUserBloc userBloc;
  late StreamController<UserState> userStates;
  late UserState userState;
  late SignInRequest signInRequest;
  late RegistrationRequest registrationRequest;
  late ClientRouteRegistry routeRegistry;

  setUp(() {
    userBloc = _MockUserBloc();
    userStates = StreamController<UserState>.broadcast();
    userState = _guest;
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => userStates.stream);
    when(() => userBloc.close()).thenAnswer((_) async {});
    final authPhoneBloc = _MockAuthPhoneBloc();
    when(() => authPhoneBloc.state).thenReturn(const AuthPhoneState());
    when(
      () => authPhoneBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(authPhoneBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AuthPhoneBloc>(authPhoneBloc);
    final authProviderBloc = _MockAuthProviderBloc();
    when(() => authProviderBloc.state).thenReturn(
      const AuthProviderState(appleAvailable: false, googleAvailable: false),
    );
    when(
      () => authProviderBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(authProviderBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AuthProviderBloc>(authProviderBloc);
    // Loaded: the registration shows its consents step.
    final registrationBloc = _MockRegistrationBloc();
    when(() => registrationBloc.state).thenReturn(
      RegistrationState(
        loadStatus: const StateStatus.success(),
        data: RegistrationData(
          documents: [
            for (final type in LegalDocumentType.values)
              LegalDocument(type: type, version: '1.0', title: type.name),
          ],
          cities: const [
            CatalogCity(
              id: SeededCatalogRepository.almatyId,
              slug: 'almaty',
              name: 'Almaty',
              isDefault: true,
            ),
          ],
          categories: const [],
          defaultCityId: SeededCatalogRepository.almatyId,
        ),
      ),
    );
    when(
      () => registrationBloc.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(registrationBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<RegistrationBloc>(registrationBloc);
  });

  tearDown(() async {
    await userStates.close();
    await GetIt.instance.reset();
  });

  Future<void> emitUser(WidgetTester tester, UserState state) async {
    userState = state;
    userStates.add(state);
    await tester.pumpAndSettle();
  }

  /// Pumps the app router with the app's own route registry, or
  /// [registry] when given.
  Future<void> pumpApp(
    WidgetTester tester, {
    UserState? state,
    ClientRouteRegistry? registry,
  }) async {
    userState = state ?? _guest;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = ClientAppRouter();
    addTearDown(router.dispose);
    signInRequest = SignInRequest();
    addTearDown(signInRequest.dispose);
    registrationRequest = RegistrationRequest();
    addTearDown(registrationRequest.dispose);
    routeRegistry =
        registry ??
        buildClientRouteRegistry(
          signInRequest,
          registrationRequest,
          openPhoneVerification: () async => true,
        );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: signInRequest),
          RepositoryProvider.value(value: registrationRequest),
          RepositoryProvider.value(value: routeRegistry),
        ],
        child: BlocProvider<UserBloc>.value(
          value: userBloc,
          child: MaterialApp.router(
            routerConfig: router.config(),
            theme: KezinTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates:
                AppLocalizationConfig.appLocalizationsDelegates,
            supportedLocales: AppLocalizationConfig.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder item(String label) => find.widgetWithText(KezinNavigationItem, label);

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(item(label));
    await tester.pumpAndSettle();
  }

  group('guest', () {
    testWidgets('lands on the Feed with the five-item navigation', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
      expect(find.byType(KezinCreateDestination), findsOneWidget);
      final labels = ['Feed', 'My events', 'Notifications', 'Profile'];
      final xs = [for (final label in labels) tester.getCenter(item(label)).dx];
      final create = tester.getCenter(find.byType(KezinCreateDestination)).dx;
      expect(xs[0] < xs[1] && xs[1] < create, isTrue);
      expect(create < xs[2] && xs[2] < xs[3], isTrue);
      expect(find.text('No meetups yet'), findsOneWidget);
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(signInRequest.requested.value, isFalse);
    });

    for (final (tab, title) in [
      ('My events', 'Your meetups will be here'),
      ('Notifications', 'Your notifications will be here'),
      ('Profile', 'Create your profile'),
    ]) {
      testWidgets('sees the registration wall on $tab', (tester) async {
        await pumpApp(tester);

        await tapTab(tester, tab);

        expect(find.text(title), findsOneWidget);
        expect(find.byType(KezinRegistrationWall), findsOneWidget);
        expect(find.byType(ClientMainNavigationBar), findsOneWidget);
        // The profile shell (and its UserProfileBloc from DI) is never
        // built: building it without DI would throw.
        expect(tester.takeException(), isNull);
        expect(find.byType(UserProfileScreen), findsNothing);
      });
    }

    testWidgets('the wall scrolls behind the floating bar, not cut at it', (
      tester,
    ) async {
      await pumpApp(tester);

      await tapTab(tester, 'My events');

      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final viewport = tester.getRect(
        find
            .descendant(
              of: find.byType(GuestTabWall),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(viewport.bottom, screenHeight);
      expect(
        viewport.bottom,
        greaterThan(tester.getRect(find.byType(ClientMainNavigationBar)).top),
      );
    });

    testWidgets('⊕ asks for sign-in', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pump();

      expect(signInRequest.requested.value, isTrue);
    });

    testWidgets('the wall actions ask for registration and sign-in', (
      tester,
    ) async {
      final signInRequests = <SignInRouteContract>[];
      await pumpApp(
        tester,
        registry: ClientRouteRegistry()
          ..register<SignInRouteContract>(signInRequests.add),
      );
      await tapTab(tester, 'Notifications');

      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.ensureVisible(
        find.text('Already have an account? Sign in'),
      );
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pump();

      expect(signInRequests, [
        const SignInRouteContract(mode: SignInMode.register),
        const SignInRouteContract(),
      ]);
    });

    testWidgets('re-tap scrolls only the active tab to its top', (
      tester,
    ) async {
      await pumpApp(tester);
      ScrollPosition position(String wallTitle) => tester
          .state<ScrollableState>(
            find
                .ancestor(
                  of: find.text(wallTitle, skipOffstage: false),
                  matching: find.byType(Scrollable, skipOffstage: false),
                )
                .first,
          )
          .position;
      const myEvents = 'Your meetups will be here';
      const notifications = 'Your notifications will be here';

      await tapTab(tester, 'My events');
      position(myEvents).jumpTo(150);
      await tapTab(tester, 'Notifications');
      position(notifications).jumpTo(150);
      await tester.pump();

      await tapTab(tester, 'Notifications');

      expect(position(notifications).pixels, 0);
      expect(position(myEvents).pixels, 150);
    });
  });

  group('sign-in flow', () {
    final authScreen = find.widgetWithText(KezinAppBar, 'Sign in');

    testWidgets('⊕ stacks sign-in over the shell; close returns to the tab', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');

      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      await tester.tap(
        find.descendant(of: authScreen, matching: find.byType(KezinIconButton)),
      );
      await tester.pumpAndSettle();

      expect(authScreen, findsNothing);
      expect(find.text('Your notifications will be here'), findsOneWidget);
      expect(
        tester.widget<KezinNavigationItem>(item('Notifications')).selected,
        isTrue,
      );

      // The request was cleared, so asking again opens the flow again.
      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);
    });

    testWidgets('system Back closes the flow', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'My events');
      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(authScreen, findsNothing);
      expect(find.text('Your meetups will be here'), findsOneWidget);
    });

    testWidgets('the tab survives the session loading after sign-in', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      await emitUser(tester, const UserState(status: StateStatus.loading()));
      expect(authScreen, findsOneWidget);
      await emitUser(tester, _signedIn);

      expect(authScreen, findsNothing);
      expect(
        tester.widget<KezinNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
      expect(signInRequest.requested.value, isFalse);
    });

    testWidgets('a signed-in user replaces the flow with the shell', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();

      await emitUser(tester, _signedIn);
      expect(authScreen, findsNothing);
      expect(find.byType(ClientMainNavigationBar), findsOneWidget);

      // Signing out later lands on the guest Feed without the flow.
      await emitUser(tester, _guest);
      expect(authScreen, findsNothing);
      expect(find.text('No meetups yet'), findsOneWidget);
    });
  });

  group('registration (Story 101.3)', () {
    final registration = find.widgetWithText(KezinAppBar, 'Registration');
    final back = find.descendant(
      of: find.byType(KezinAppBar),
      matching: find.byType(KezinIconButton),
    );

    testWidgets('replaces the flow; back returns to the same tab', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();

      routeRegistry.open(const RegistrationRouteContract());
      await tester.pumpAndSettle();

      expect(registration, findsOneWidget);
      expect(find.widgetWithText(KezinAppBar, 'Sign in'), findsNothing);

      await tester.tap(back);
      await tester.pumpAndSettle();

      expect(registration, findsNothing);
      expect(registrationRequest.requested.value, isFalse);
      expect(find.text('Your notifications will be here'), findsOneWidget);
      expect(
        tester.widget<KezinNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
    });

    testWidgets('an expired token returns to the phone step (D6)', (
      tester,
    ) async {
      await pumpApp(tester);
      routeRegistry.open(const RegistrationRouteContract());
      await tester.pumpAndSettle();
      expect(registration, findsOneWidget);

      routeRegistry.open(const SignInRouteContract());
      await tester.pumpAndSettle();

      expect(registration, findsNothing);
      expect(registrationRequest.requested.value, isFalse);
      expect(find.widgetWithText(KezinAppBar, 'Sign in'), findsOneWidget);
    });

    testWidgets('the registered user lands on the Feed (D6)', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      routeRegistry.open(const RegistrationRouteContract());
      await tester.pumpAndSettle();

      // The account is created: the session loads under the flow.
      await emitUser(tester, const UserState(status: StateStatus.loading()));
      expect(registration, findsOneWidget);

      await emitUser(tester, _signedIn);
      expect(registrationRequest.requested.value, isFalse);
      expect(registration, findsNothing);
      expect(tester.widget<KezinNavigationItem>(item('Feed')).selected, isTrue);

      // Signing out later lands on the guest Feed without the flow.
      await emitUser(tester, _guest);
      expect(registration, findsNothing);
      expect(find.text('No meetups yet'), findsOneWidget);
    });
  });

  group('signed in', () {
    testWidgets('My events and Notifications show placeholders', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      await tapTab(tester, 'My events');
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(find.text('Meetups you join or host will appear here.'), findsOne);

      await tapTab(tester, 'Notifications');
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(find.text('No notifications yet'), findsOneWidget);
    });

    testWidgets('⊕ does nothing until event creation exists', (tester) async {
      await pumpApp(tester, state: _signedIn);

      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pump();

      expect(signInRequest.requested.value, isFalse);
    });

    testWidgets('signing out lands on the guest Feed', (tester) async {
      await pumpApp(tester, state: _signedIn);
      await tapTab(tester, 'Notifications');

      await emitUser(tester, _guest);

      expect(find.text('No meetups yet'), findsOneWidget);
      final feed = tester.widget<KezinNavigationItem>(item('Feed'));
      expect(feed.selected, isTrue);
    });
  });

  group('ClientMainNavigationBar badges', () {
    Future<void> pumpBar(
      WidgetTester tester, {
      int? myEvents,
      int? notifications,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        home: Scaffold(
          bottomNavigationBar: ClientMainNavigationBar(
            selectedTab: ClientMainTab.feed,
            onTabSelected: (_) {},
            onCreate: () {},
            myEventsBadgeCount: myEvents,
            notificationsBadgeCount: notifications,
          ),
        ),
      ),
    );

    testWidgets('are hidden for null or zero', (tester) async {
      await pumpBar(tester, notifications: 0);
      await tester.pumpAndSettle();

      expect(find.byType(KezinBadge), findsNothing);
    });

    testWidgets('show the count on My events and Notifications', (
      tester,
    ) async {
      await pumpBar(tester, myEvents: 3, notifications: 12);
      await tester.pumpAndSettle();

      final badges = tester
          .widgetList<KezinBadge>(find.byType(KezinBadge))
          .map((badge) => badge.count);
      expect(badges, [3, 12]);
      expect(
        find.descendant(
          of: item('My events'),
          matching: find.byType(KezinBadge),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: item('Notifications'),
          matching: find.byType(KezinBadge),
        ),
        findsOneWidget,
      );
    });
  });

  test('the shell tabs follow the ClientMainTab order', () {
    final router = ClientAppRouter();
    addTearDown(router.dispose);
    final root = router.routes.firstWhere(
      (route) => route.name == RootNavigationRoute.name,
    );
    final shell = (root.children ?? const <AutoRoute>[]).firstWhere(
      (route) => route.name == MainNavigationRoute.name,
    );

    final tabs = shell.children ?? const <AutoRoute>[];
    expect(
      [for (final route in tabs) route.name],
      [
        FeedTabRoute.name,
        MyEventsTabRoute.name,
        NotificationsTabRoute.name,
        ProfileTabRoute.name,
      ],
    );
    expect(ClientMainTab.values.length, tabs.length);
  });

  group('buildClientRouteRegistry', () {
    for (final mode in SignInMode.values) {
      test('SignInRouteContract($mode) requests sign-in', () {
        final request = SignInRequest();
        addTearDown(request.dispose);
        final registration = RegistrationRequest();
        addTearDown(registration.dispose);

        buildClientRouteRegistry(
          request,
          registration,
          openPhoneVerification: () async => true,
        ).open(SignInRouteContract(mode: mode));

        expect(request.requested.value, isTrue);
        expect(registration.requested.value, isFalse);
      });
    }

    test('SignInRouteContract replaces the registration (D6)', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest()..request();
      addTearDown(registration.dispose);

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
      ).open(const SignInRouteContract());

      expect(request.requested.value, isTrue);
      expect(registration.requested.value, isFalse);
    });

    test('a completed registration is cleared and counted', () {
      final registration = RegistrationRequest()..request();
      addTearDown(registration.dispose);

      registration.complete();

      expect(registration.requested.value, isFalse);
      expect(registration.completions.value, 1);
    });

    for (final (opened, reported) in [
      (true, true),
      (false, false),
      (null, false),
    ]) {
      test(
        'PhoneVerificationRouteContract reports $opened as $reported',
        () async {
          final request = SignInRequest();
          addTearDown(request.dispose);
          final registration = RegistrationRequest();
          addTearDown(registration.dispose);
          final results = <bool>[];

          buildClientRouteRegistry(
            request,
            registration,
            openPhoneVerification: () async => opened,
          ).open(PhoneVerificationRouteContract(onCompleted: results.add));
          await pumpEventQueue();

          expect(results, [reported]);
          expect(request.requested.value, isFalse);
        },
      );
    }

    test('an opener that throws reports false', () async {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      final results = <bool>[];

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () => throw StateError('no router'),
      ).open(PhoneVerificationRouteContract(onCompleted: results.add));
      await pumpEventQueue();

      expect(results, [false]);
    });

    test('the registry can open the phone verification', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);

      final registry = buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
      );

      expect(
        registry.canOpen(PhoneVerificationRouteContract(onCompleted: (_) {})),
        isTrue,
      );
    });

    test('RegistrationRouteContract replaces sign-in with registration', () {
      final request = SignInRequest()..request();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
      ).open(const RegistrationRouteContract());

      expect(request.requested.value, isFalse);
      expect(registration.requested.value, isTrue);
    });
  });

  test('a route without showBottomNav hides the bar', () {
    final visibility = <bool>[];
    BottomNavVisibilityObserver(
      onVisibilityChanged: visibility.add,
    ).didPush(
      MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
      null,
    );

    expect(visibility, [false]);
  });
}
