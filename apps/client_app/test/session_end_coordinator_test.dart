import 'dart:async';

import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/session_end_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/screens/main_navigation_screen.dart';
// The phone step's bloc is internal to client_auth; the test provides a mock
// of it the way the app's DI does.
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_provider/auth_provider_bloc.dart';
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
  late ClientAppRouter router;
  late SessionEndCoordinator coordinator;

  setUpAll(() {
    registerFallbackValue(const UserEvent.refreshUser());
  });

  setUp(() {
    userBloc = _MockUserBloc();
    userStates = StreamController<UserState>.broadcast();
    userState = _signedIn;
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => userStates.stream);
    when(() => userBloc.close()).thenAnswer((_) async {});
    final authPhoneBloc = _MockAuthPhoneBloc();
    when(() => authPhoneBloc.state).thenReturn(const AuthPhoneState());
    when(() => authPhoneBloc.stream).thenAnswer((_) => const Stream.empty());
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
  });

  tearDown(() async {
    coordinator.dispose();
    await userStates.close();
    await GetIt.instance.reset();
  });

  Future<void> pumpApp(WidgetTester tester, {UserState? state}) async {
    userState = state ?? _signedIn;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = ClientAppRouter();
    addTearDown(router.dispose);
    signInRequest = SignInRequest();
    addTearDown(signInRequest.dispose);
    final registrationRequest = RegistrationRequest();
    addTearDown(registrationRequest.dispose);
    final routeRegistry = buildClientRouteRegistry(
      signInRequest,
      registrationRequest,
      openPhoneVerification: () async => true,
    );
    coordinator = SessionEndCoordinator(
      userBloc: userBloc,
      signInRequest: signInRequest,
      context: () => router.navigatorKey.currentContext,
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

  /// A form pushed over the Feed tab, the way a feature screen is.
  Future<void> openForm(WidgetTester tester) async {
    Navigator.of(tester.element(find.text('No meetups yet'))).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: TextField(key: Key('form'))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('form')), 'My meetup');
  }

  testWidgets('an expired session asks to sign in over the same screen and '
      'keeps the form values (AC13)', (tester) async {
    await pumpApp(tester);
    await openForm(tester);
    final shell = tester.state(
      find.byType(MainNavigationScreen, skipOffstage: false),
    );

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsOneWidget);
    expect(find.text('My meetup'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(signInRequest.requested.value, isTrue);
    expect(find.widgetWithText(KezinAppBar, 'Sign in'), findsOneWidget);

    // The user signs in again: the flow closes onto the same screen.
    expect(coordinator.completeReSignIn(), isTrue);
    await tester.pump();
    verify(() => userBloc.add(any())).called(1);
    userStates.add(_signedIn);
    await tester.pumpAndSettle();

    expect(signInRequest.requested.value, isFalse);
    expect(find.widgetWithText(KezinAppBar, 'Sign in'), findsNothing);
    expect(find.text('My meetup'), findsOneWidget);
    expect(
      tester.state(find.byType(MainNavigationScreen, skipOffstage: false)),
      same(shell),
    );
  });

  testWidgets('Not now ends in guest mode', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
    expect(signInRequest.requested.value, isFalse);
  });

  testWidgets('closing the sign-in flow without signing in ends in guest '
      'mode', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    signInRequest.clear();
    await tester.pumpAndSettle();

    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });

  testWidgets('a revoked session shows one popup, then guest mode (A19)', (
    tester,
  ) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.revoked));
    unawaited(coordinator.handle(SessionEndReason.revoked));
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsOneWidget);
    verifyNever(() => userBloc.add(any()));

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsNothing);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });

  testWidgets('a guest sees no dialog, only a reload', (tester) async {
    await pumpApp(
      tester,
      state: const UserState(status: StateStatus.success()),
    );

    await coordinator.handle(SessionEndReason.expired);
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsNothing);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });
}
