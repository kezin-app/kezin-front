import 'dart:async';

import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/presentation/navigation/pending_intent_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockUserBloc extends Mock implements UserBloc {}

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

class _MockClear extends Mock implements ClearPendingIntentUseCase {}

User _user({UserStatus status = UserStatus.active, bool uploaded = true}) =>
    User(
      id: 'user-1',
      email: 'user@example.com',
      role: UserRole.user,
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
      isUserDataUploaded: uploaded,
    );

UserState _stateOf(User? user) =>
    UserState(user: user, status: const StateStatus.success());

const _createEvent = PendingAction(type: PendingAction.createEventType);

void main() {
  usePackageAssets();

  late _MockUserBloc userBloc;
  late _MockResolve resolve;
  late _MockClear clear;
  late PendingActionRegistry handlers;
  late ClientRouteRegistry routes;
  late PendingTabSelection tabs;
  late GlobalKey<NavigatorState> navigatorKey;
  late PendingIntentCoordinator coordinator;
  late UserState userState;

  setUpAll(() {
    registerFallbackValue(
      ResolvePendingIntentParams(
        user: _user(),
        handlers: PendingActionRegistry(),
      ),
    );
    registerFallbackValue(const NoParams());
    registerFallbackValue(const UserEvent.refreshUser());
  });

  setUp(() {
    userBloc = _MockUserBloc();
    resolve = _MockResolve();
    clear = _MockClear();
    handlers = PendingActionRegistry();
    routes = ClientRouteRegistry();
    tabs = PendingTabSelection();
    addTearDown(tabs.dispose);
    navigatorKey = GlobalKey<NavigatorState>();
    userState = _stateOf(_user());
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => clear(any())).thenAnswer((_) async => const Right(unit));
    coordinator = PendingIntentCoordinator(
      userBloc: userBloc,
      resolveUseCase: resolve,
      clearUseCase: clear,
      handlers: handlers,
      routes: routes,
      tabSelection: tabs,
      context: () => navigatorKey.currentContext,
    );
  });

  void resolveTo(PendingResolution resolution) =>
      when(() => resolve(any())).thenAnswer((_) async => Right(resolution));

  Future<void> pumpHost(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
      supportedLocales: AppLocalizationConfig.supportedLocales,
      home: const Scaffold(body: SizedBox.shrink()),
    ),
  );

  group('destinations', () {
    test('a tab is selected in the shell', () async {
      resolveTo(
        const OpenPendingDestination(
          PendingDestination.tab(ClientMainTab.notifications),
        ),
      );

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, ClientMainTab.notifications);
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
    });

    test('a profile opens through its contract', () async {
      final opened = <ProfileRouteContract>[];
      routes.register<ProfileRouteContract>(opened.add);
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.onAuthenticated();

      expect(opened, [const ProfileRouteContract('user-9')]);
      expect(tabs.requested.value, isNull);
    });

    test('a request opens through its contract (A18)', () async {
      final opened = <RequestRouteContract>[];
      routes.register<RequestRouteContract>(opened.add);
      resolveTo(
        const OpenPendingDestination(PendingDestination.request('request-5')),
      );

      await coordinator.onAuthenticated();

      expect(opened, [const RequestRouteContract('request-5')]);
      expect(tabs.requested.value, isNull);
    });

    test('a request without an opener leaves the Feed alone', () async {
      resolveTo(
        const OpenPendingDestination(PendingDestination.request('request-5')),
      );

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, isNull);
    });

    test('a profile without an opener leaves the Feed alone (A26)', () async {
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, isNull);
    });

    test('nothing pending does nothing', () async {
      resolveTo(const NoPendingResolution());

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, isNull);
    });

    test('an unreadable store does nothing', () async {
      when(() => resolve(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, isNull);
    });
  });

  group('users that cannot resume', () {
    test(
      'a guest after the load keeps the intent for the next sign-in',
      () async {
        userState = _stateOf(null);

        await coordinator.onAuthenticated();

        verifyNever(() => resolve(any()));
        verifyNever(() => clear(any()));
      },
    );

    test('a user the use case refuses leaves no stale tab request', () async {
      tabs.request(ClientMainTab.profile);
      resolveTo(const NoPendingResolution());

      await coordinator.onAuthenticated();

      expect(tabs.requested.value, isNull);
    });
  });

  test('two authenticated events resolve once', () async {
    final gate = Completer<Either<Failure, PendingResolution>>();
    when(() => resolve(any())).thenAnswer((_) => gate.future);

    final first = coordinator.onAuthenticated();
    await coordinator.onAuthenticated();
    gate.complete(const Right(NoPendingResolution()));
    await first;

    verify(() => resolve(any())).called(1);
  });

  group('profile destination errors', () {
    test('a throwing opener is reported and the Feed stays', () async {
      final errors = <Object>[];
      coordinator = PendingIntentCoordinator(
        userBloc: userBloc,
        resolveUseCase: resolve,
        clearUseCase: clear,
        handlers: handlers,
        routes: routes,
        tabSelection: tabs,
        context: () => null,
        onError: (error, _) => errors.add(error),
      );
      routes.register<ProfileRouteContract>((_) => throw StateError('boom'));
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.onAuthenticated();

      expect(errors, hasLength(1));
      expect(tabs.requested.value, isNull);
    });

    test('a missing opener does nothing and reports nothing', () async {
      final errors = <Object>[];
      coordinator = PendingIntentCoordinator(
        userBloc: userBloc,
        resolveUseCase: resolve,
        clearUseCase: clear,
        handlers: handlers,
        routes: routes,
        tabSelection: tabs,
        context: () => null,
        onError: (error, _) => errors.add(error),
      );
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.onAuthenticated();

      expect(errors, isEmpty);
    });
  });

  group('actions', () {
    late List<PendingAction> runs;

    void registerHandler({bool throws = false}) {
      runs = [];
      handlers.register(
        PendingAction.createEventType,
        PendingActionHandler(
          label: (_) => 'creating an event',
          run: (_, action) async {
            runs.add(action);
            if (throws) throw StateError('failed');
          },
        ),
      );
    }

    testWidgets('the prompt names the action and nothing runs before Confirm', (
      tester,
    ) async {
      await pumpHost(tester);
      registerHandler();
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.onAuthenticated());
      await tester.pumpAndSettle();

      expect(find.text('Continue with creating an event?'), findsOneWidget);
      expect(runs, isEmpty);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(runs, [_createEvent]);
      expect(find.text('Continue with creating an event?'), findsNothing);
    });

    testWidgets('Cancel runs nothing', (tester) async {
      await pumpHost(tester);
      registerHandler();
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.onAuthenticated());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(runs, isEmpty);
      expect(find.text('Continue with creating an event?'), findsNothing);
    });

    testWidgets('a handler that throws shows an error Snackbar', (
      tester,
    ) async {
      await pumpHost(tester);
      registerHandler(throws: true);
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.onAuthenticated());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      // The Snackbar closes by itself, so the frames are stepped.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(runs, [_createEvent]);
      expect(
        find.text('Could not complete the action. Try again.'),
        findsOneWidget,
      );
    });

    testWidgets('an action whose handler vanished shows no prompt', (
      tester,
    ) async {
      await pumpHost(tester);
      resolveTo(const ConfirmPendingAction(_createEvent));

      await coordinator.onAuthenticated();
      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsNothing);
    });
  });

  test('clear forgets the pending intent and a waiting tab', () async {
    tabs.request(ClientMainTab.profile);

    await coordinator.clear();

    expect(tabs.requested.value, isNull);

    verify(() => clear(any())).called(1);
  });
}
