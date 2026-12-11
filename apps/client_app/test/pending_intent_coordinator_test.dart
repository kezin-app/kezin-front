import 'dart:async';

import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/presentation/navigation/pending_intent_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

class _MockClear extends Mock implements ClearPendingIntentUseCase {}

User _user({UserStatus status = UserStatus.active}) => User(
  id: 'user-1',
  email: 'user@example.com',
  role: UserRole.user,
  status: status,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

const _createEvent = PendingAction(type: PendingAction.createEventType);

void main() {
  usePackageAssets();

  late _MockResolve resolve;
  late _MockClear clear;
  late PendingActionRegistry handlers;
  late List<String> opened;
  late PendingTabSelection tabs;
  late GlobalKey<NavigatorState> navigatorKey;
  late PendingIntentCoordinator coordinator;

  setUpAll(() {
    registerFallbackValue(
      ResolvePendingIntentParams(
        user: _user(),
        handlers: PendingActionRegistry(),
      ),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    resolve = _MockResolve();
    clear = _MockClear();
    handlers = PendingActionRegistry();
    opened = [];
    tabs = PendingTabSelection();
    addTearDown(tabs.dispose);
    navigatorKey = GlobalKey<NavigatorState>();
    when(() => clear(any())).thenAnswer((_) async => const Right(unit));
    coordinator = PendingIntentCoordinator(
      resolveUseCase: resolve,
      clearUseCase: clear,
      handlers: handlers,
      openPath: opened.add,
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

      await coordinator.resume(_user());

      expect(tabs.requested.value, ClientMainTab.notifications);
    });

    test('a profile opens through its path (A26)', () async {
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.resume(_user());

      expect(opened, [ClientProfilePaths.publicProfileOf('user-9')]);
      expect(tabs.requested.value, isNull);
    });

    test('a request opens through its path (A18)', () async {
      resolveTo(
        const OpenPendingDestination(PendingDestination.request('request-5')),
      );

      await coordinator.resume(_user());

      expect(opened, [ClientProfilePaths.requestDetailOf('request-5')]);
      expect(tabs.requested.value, isNull);
    });

    test('an id with reserved characters stays one path segment', () async {
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('a/b c')),
      );

      await coordinator.resume(_user());

      expect(opened, [ClientProfilePaths.publicProfileOf('a/b c')]);
      expect(opened.single, isNot(contains('a/b')));
    });

    test('nothing pending does nothing', () async {
      resolveTo(const NoPendingResolution());

      await coordinator.resume(_user());

      expect(tabs.requested.value, isNull);
    });

    test('an unreadable store does nothing', () async {
      when(() => resolve(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      await coordinator.resume(_user());

      expect(tabs.requested.value, isNull);
    });
  });

  test('a user the use case refuses leaves no stale tab request', () async {
    tabs.request(ClientMainTab.profile);
    resolveTo(const NoPendingResolution());

    await coordinator.resume(_user());

    expect(tabs.requested.value, isNull);
  });

  test('two resumes resolve once', () async {
    final gate = Completer<Either<Failure, PendingResolution>>();
    when(() => resolve(any())).thenAnswer((_) => gate.future);

    final first = coordinator.resume(_user());
    await coordinator.resume(_user());
    gate.complete(const Right(NoPendingResolution()));
    await first;

    verify(() => resolve(any())).called(1);
  });

  group('destination errors', () {
    test('a throwing path opener is reported and the Feed stays', () async {
      final errors = <Object>[];
      coordinator = PendingIntentCoordinator(
        resolveUseCase: resolve,
        clearUseCase: clear,
        handlers: handlers,
        openPath: (_) => throw StateError('boom'),
        tabSelection: tabs,
        context: () => null,
        onError: (error, _) => errors.add(error),
      );
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.resume(_user());

      expect(errors, hasLength(1));
      expect(tabs.requested.value, isNull);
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

      unawaited(coordinator.resume(_user()));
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

      unawaited(coordinator.resume(_user()));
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

      unawaited(coordinator.resume(_user()));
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

      await coordinator.resume(_user());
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
