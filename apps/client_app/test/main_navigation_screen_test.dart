import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/observers/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/common/presentation/screens/user_profile_screen.dart';
import 'package:client_app/src/common/presentation/widgets/client_main_navigation_bar.dart';
import 'package:client_app/src/common/presentation/widgets/guest_tab_wall.dart';
import 'package:client_app/src/common/presentation/widgets/maintenance_overlay.dart';
import 'package:client_app/src/common/presentation/widgets/mandatory_update_overlay.dart';
// The phone step's and the registration's blocs are internal to
// client_auth; the test provides mocks of them the way the app's DI does.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_provider/auth_provider_bloc.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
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

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

class _MockMaintenanceBloc extends Mock implements MaintenanceBloc {}

class _MockFeedBloc extends Mock implements FeedBloc {}

class _MockFeedModeBloc extends Mock implements FeedModeBloc {}

class _MockFeedFiltersBloc extends Mock implements FeedFiltersBloc {}

class _MockFeedSaveBloc extends Mock implements FeedSaveBloc {}

class _MockFilterOptionsBloc extends Mock implements FilterOptionsBloc {}

class _MockAuthPhoneBloc extends Mock implements AuthPhoneBloc {}

class _MockAuthProviderBloc extends Mock implements AuthProviderBloc {}

class _MockRegistrationBloc extends Mock implements RegistrationBloc {}

class _MockMyEventsListBloc extends Mock implements MyEventsListBloc {}

class _MockSavedEventsBloc extends Mock implements SavedEventsBloc {}

class _MockNotificationCenterBloc extends Mock
    implements NotificationCenterBloc {}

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
  setUpAll(() {
    registerFallbackValue(const FeedEvent.started());
    registerFallbackValue(const FeedSaveEvent.toggled('e', saved: true));
    registerFallbackValue(const NotificationCenterStarted());
    registerFallbackValue(const MyEventsListEvent.loaded());
    registerFallbackValue(const SavedEventsEvent.loaded());
    registerFallbackValue(const FeedModeEvent.started());
    registerFallbackValue(const FeedFiltersEvent.started());
    registerFallbackValue(const FilterOptionsEvent.started(languageCode: 'en'));
    // setUp stubs the maintenance bloc for every group, not only the
    // maintenance one, so a single group also runs on its own.
    registerFallbackValue(const MaintenanceEvent.started());
  });

  usePackageAssets();

  late _MockUserBloc userBloc;
  late _MockAppUpdateBloc appUpdateBloc;
  late _MockMaintenanceBloc maintenanceBloc;
  late StreamController<MaintenanceState> maintenanceStates;
  late MaintenanceState maintenanceState;
  late StreamController<AppUpdateState> appUpdateStates;
  late AppUpdateState appUpdateState;
  late StreamController<UserState> userStates;
  late UserState userState;
  late SignInRequest signInRequest;
  late RegistrationRequest registrationRequest;
  late AccountDeletionRequest deletionRequest;
  late List<AppealRouteContract> appeals;
  late ClientRouteRegistry routeRegistry;
  late PendingTabSelection pendingTabs;

  setUp(() {
    userBloc = _MockUserBloc();
    appUpdateBloc = _MockAppUpdateBloc();
    maintenanceBloc = _MockMaintenanceBloc();
    maintenanceStates = StreamController<MaintenanceState>.broadcast();
    maintenanceState = const MaintenanceState();
    when(() => maintenanceBloc.state).thenAnswer((_) => maintenanceState);
    when(() => maintenanceBloc.stream)
        .thenAnswer((_) => maintenanceStates.stream);
    when(() => maintenanceBloc.close()).thenAnswer((_) async {});
    when(() => maintenanceBloc.add(any())).thenReturn(null);
    appUpdateStates = StreamController<AppUpdateState>.broadcast();
    appUpdateState = const AppUpdateState();
    when(() => appUpdateBloc.state).thenAnswer((_) => appUpdateState);
    when(() => appUpdateBloc.stream).thenAnswer((_) => appUpdateStates.stream);
    when(() => appUpdateBloc.close()).thenAnswer((_) async {});
    userStates = StreamController<UserState>.broadcast();
    userState = _guest;
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => userStates.stream);
    when(() => userBloc.close()).thenAnswer((_) async {});
    // The Feed tab (Story 103.3) owns a bloc from DI; here it stays loading.
    final feedBloc = _MockFeedBloc();
    when(() => feedBloc.state).thenReturn(const FeedState());
    when(() => feedBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedBloc.close).thenAnswer((_) async {});
    when(() => feedBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedBloc>(feedBloc);
    final feedModeBloc = _MockFeedModeBloc();
    when(() => feedModeBloc.state).thenReturn(const FeedModeState());
    when(() => feedModeBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedModeBloc.close).thenAnswer((_) async {});
    when(() => feedModeBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedModeBloc>(feedModeBloc);
    final feedFiltersBloc = _MockFeedFiltersBloc();
    when(() => feedFiltersBloc.state).thenReturn(const FeedFiltersState());
    when(() => feedFiltersBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedFiltersBloc.close).thenAnswer((_) async {});
    when(() => feedFiltersBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedFiltersBloc>(feedFiltersBloc);
    // The feed cards' Save toggle (M-08) owns a bloc from DI; it stays idle.
    final feedSaveBloc = _MockFeedSaveBloc();
    when(() => feedSaveBloc.state).thenReturn(const FeedSaveState());
    when(() => feedSaveBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedSaveBloc.close).thenAnswer((_) async {});
    when(() => feedSaveBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedSaveBloc>(feedSaveBloc);
    final filterOptionsBloc = _MockFilterOptionsBloc();
    when(() => filterOptionsBloc.state).thenReturn(const FilterOptionsState());
    when(() => filterOptionsBloc.stream)
        .thenAnswer((_) => const Stream.empty());
    when(filterOptionsBloc.close).thenAnswer((_) async {});
    when(() => filterOptionsBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FilterOptionsBloc>(filterOptionsBloc);
    final authPhoneBloc = _MockAuthPhoneBloc();
    when(() => authPhoneBloc.state).thenReturn(const AuthPhoneState());
    when(() => authPhoneBloc.stream).thenAnswer((_) => const Stream.empty());
    when(authPhoneBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AuthPhoneBloc>(authPhoneBloc);
    final authProviderBloc = _MockAuthProviderBloc();
    when(() => authProviderBloc.state).thenReturn(
      const AuthProviderState(appleAvailable: false, googleAvailable: false),
    );
    when(() => authProviderBloc.stream).thenAnswer((_) => const Stream.empty());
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
    when(() => registrationBloc.stream).thenAnswer((_) => const Stream.empty());
    when(registrationBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<RegistrationBloc>(registrationBloc);
    // The My events tab of a signed-in user (Story 107.1) stays loading.
    final myEventsListBloc = _MockMyEventsListBloc();
    when(() => myEventsListBloc.state).thenReturn(const MyEventsListState());
    when(() => myEventsListBloc.stream).thenAnswer((_) => const Stream.empty());
    when(myEventsListBloc.close).thenAnswer((_) async {});
    when(() => myEventsListBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactoryParam<MyEventsListBloc, PlanSection, String>(
      (_, _) => myEventsListBloc,
    );
    final savedEventsBloc = _MockSavedEventsBloc();
    when(() => savedEventsBloc.state).thenReturn(const SavedEventsState());
    when(() => savedEventsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(savedEventsBloc.close).thenAnswer((_) async {});
    when(() => savedEventsBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactory<SavedEventsBloc>(() => savedEventsBloc);
    // The Notifications tab of a signed-in user (Story 110.1) stays loading.
    final notificationCenterBloc = _MockNotificationCenterBloc();
    when(() => notificationCenterBloc.state)
        .thenReturn(const NotificationCenterState());
    when(() => notificationCenterBloc.stream)
        .thenAnswer((_) => const Stream.empty());
    when(notificationCenterBloc.close).thenAnswer((_) async {});
    when(() => notificationCenterBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactoryParam<NotificationCenterBloc, String, void>(
      (_, _) => notificationCenterBloc,
    );
  });

  tearDown(() async {
    await userStates.close();
    await appUpdateStates.close();
    await maintenanceStates.close();
    await GetIt.instance.reset();
  });

  Future<void> emitAppUpdate(WidgetTester tester, AppUpdateState state) async {
    appUpdateState = state;
    appUpdateStates.add(state);
    await tester.pumpAndSettle();
  }

  Future<void> emitMaintenance(
    WidgetTester tester,
    MaintenanceState state,
  ) async {
    maintenanceState = state;
    maintenanceStates.add(state);
    await tester.pumpAndSettle();
  }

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
    AppUpdateState appUpdate = const AppUpdateState(),
    bool dark = false,
  }) async {
    userState = state ?? _guest;
    appUpdateState = appUpdate;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The phone sign-in hero animation loops forever; reduced motion lets
    // `pumpAndSettle` finish (the same setting the client_auth harness uses).
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final router = ClientAppRouter();
    addTearDown(router.dispose);
    signInRequest = SignInRequest();
    addTearDown(signInRequest.dispose);
    registrationRequest = RegistrationRequest();
    addTearDown(registrationRequest.dispose);
    deletionRequest = AccountDeletionRequest();
    addTearDown(deletionRequest.dispose);
    appeals = [];
    pendingTabs = PendingTabSelection();
    addTearDown(pendingTabs.dispose);
    routeRegistry =
        registry ??
        buildClientRouteRegistry(
          signInRequest,
          registrationRequest,
          openPhoneVerification: () async => true,
          accountDeletionRequest: deletionRequest,
          openAppeal: appeals.add,
        );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: signInRequest),
          RepositoryProvider.value(value: registrationRequest),
          RepositoryProvider.value(value: deletionRequest),
          RepositoryProvider.value(value: routeRegistry),
          RepositoryProvider.value(value: pendingTabs),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<UserBloc>.value(value: userBloc),
            BlocProvider<AppUpdateBloc>.value(value: appUpdateBloc),
            BlocProvider<MaintenanceBloc>.value(value: maintenanceBloc),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router.config(),
            builder: (context, child) => MandatoryUpdateOverlay(
              child: MaintenanceOverlay(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            theme: dark ? KezinTheme.dark() : KezinTheme.light(),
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

  group('maintenance (Story 101.9)', () {
    // 20:00-22:00 Asia/Almaty on 1 Dec = 15:00-17:00 UTC.
    final window = MaintenanceWindow(
      startsAt: DateTime.utc(2026, 12, 1, 15),
      endsAt: DateTime.utc(2026, 12, 1, 17),
    );
    final banner = MaintenanceState(
      notice: MaintenanceNotice.banner(window),
      window: window,
    );
    final blocking = MaintenanceState(blocking: true, window: window);

    setUpAll(() => registerFallbackValue(const MaintenanceEvent.started()));

    testWidgets('nothing is shown without a window', (tester) async {
      await pumpApp(tester);

      expect(find.byType(KezinBanner), findsNothing);
      expect(find.textContaining('under maintenance'), findsNothing);
    });

    testWidgets('the banner shows the Almaty times and the feed stays '
        'usable (AC23)', (tester) async {
      await pumpApp(tester);
      await emitMaintenance(tester, banner);

      expect(
        find.text('Planned maintenance Dec 1 20:00–22:00'),
        findsOneWidget,
      );
      expect(item('Feed'), findsOneWidget);
    });

    testWidgets('the close button dismisses the banner', (tester) async {
      await pumpApp(tester);
      await emitMaintenance(tester, banner);

      await tester.tap(find.byType(KezinIconButton));

      verify(() => maintenanceBloc.add(const MaintenanceEvent.dismissed()))
          .called(1);
    });

    testWidgets('a window across midnight shows both dates', (tester) async {
      final longWindow = MaintenanceWindow(
        startsAt: DateTime.utc(2026, 12, 1, 18),
        endsAt: DateTime.utc(2026, 12, 2, 2),
      );
      await pumpApp(tester);
      await emitMaintenance(
        tester,
        MaintenanceState(
          notice: MaintenanceNotice.banner(longWindow),
          window: longWindow,
        ),
      );

      expect(
        find.text('Planned maintenance Dec 1 23:00 – Dec 2 07:00'),
        findsOneWidget,
      );
    });

    testWidgets('the blocking state names the end and Try again asks again', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitMaintenance(tester, blocking);

      expect(
        find.text('Kezin is under maintenance until Dec 1 22:00'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      verify(() => maintenanceBloc.add(const MaintenanceEvent.retryRequested()))
          .called(1);
    });

    testWidgets('Try again shows its loading state while the check runs', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitMaintenance(tester, blocking);
      maintenanceState = blocking.copyWith(retrying: true);
      maintenanceStates.add(maintenanceState);
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Kezin is under maintenance until Dec 1 22:00'),
        findsOneWidget,
      );
      final retry = find.ancestor(
        of: find.text('Try again'),
        matching: find.byType(KezinButton),
      );
      expect(tester.widget<KezinButton>(retry).loading, isTrue);
      await tester.tap(retry, warnIfMissed: false);
      verifyNever(
        () => maintenanceBloc.add(const MaintenanceEvent.retryRequested()),
      );
    });

    testWidgets('the screen beneath keeps its state and returns after the '
        'state goes (R13)', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'My events');
      final before = tester.state<State>(find.byType(GuestTabWall).first);

      await emitMaintenance(tester, blocking);
      await emitMaintenance(tester, const MaintenanceState());

      expect(find.textContaining('under maintenance'), findsNothing);
      expect(
        tester.state<State>(find.byType(GuestTabWall).first),
        same(before),
      );
    });

    testWidgets('a mandatory update wins over maintenance', (tester) async {
      await pumpApp(
        tester,
        appUpdate: const AppUpdateState(
          update: AppUpdate.mandatory(storeUrl: 'https://store.example/kezin'),
        ),
      );
      await emitMaintenance(tester, blocking);

      expect(find.text('Update the app'), findsOneWidget);
    });
  });

  group('session load failure', () {
    const failure = TimeoutFailure(source: 'test');
    const failed = UserState(status: StateStatus.error(failure));
    const loading = UserState(status: StateStatus.loading());

    Finder retry() => find.ancestor(
      of: find.text('Try again'),
      matching: find.byType(KezinButton),
    );

    Future<void> emit(WidgetTester tester, UserState state) async {
      userState = state;
      userStates.add(state);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('Try again keeps the error with its button loading', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(tester, failed);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<KezinButton>(retry()).loading, isFalse);
      await tester.tap(retry());
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);

      await emit(tester, loading);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<KezinButton>(retry()).loading, isTrue);

      await emit(tester, failed);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<KezinButton>(retry()).loading, isFalse);

      await emit(tester, loading);
      await emit(tester, _signedIn);
      expect(find.text('Unable to load your session'), findsNothing);
    });

    KezinAnswerPage page(WidgetTester tester) => tester.widget<KezinAnswerPage>(
      find.ancestor(
        of: find.text('Unable to load your session'),
        matching: find.byType(KezinAnswerPage),
      ),
    );

    testWidgets('a server failure shows the error page', (tester) async {
      await pumpApp(tester);
      await emit(tester, failed);

      expect(page(tester).status, KezinAnswerPageStatus.error);
      expect(page(tester).primaryActionLabel, 'Try again');
    });

    testWidgets('no connection shows the offline page; Try again retries', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(
        tester,
        const UserState(
          status: StateStatus.error(NoConnectionFailure(source: 'test')),
        ),
      );

      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(page(tester).status, KezinAnswerPageStatus.offline);
      await tester.tap(retry());
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
    });

    testWidgets('a first load shows no failure page over the splash', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(tester, loading);

      expect(find.text('Unable to load your session'), findsNothing);
    });
  });

  group('app update (Story 101.8)', () {
    const optional = AppUpdateState(
      update: AppUpdate.optional(
        latestVersion: '1.4.0',
        storeUrl: 'https://store.example/kezin',
      ),
    );
    const mandatory = AppUpdateState(
      update: AppUpdate.mandatory(storeUrl: 'https://store.example/kezin'),
    );

    setUp(() {
      when(() => appUpdateBloc.add(any())).thenReturn(null);
    });

    setUpAll(() => registerFallbackValue(const AppUpdateEvent.started()));

    testWidgets('nothing is shown when the app is up to date', (tester) async {
      await pumpApp(tester);

      expect(find.byType(KezinBanner), findsNothing);
      expect(find.text('Update the app'), findsNothing);
    });

    testWidgets('an optional update shows a banner above the feed (AC16)', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitAppUpdate(tester, optional);

      expect(find.byType(KezinBanner), findsOneWidget);
      expect(find.text('A new version is available'), findsOneWidget);
      expect(item('Feed'), findsOneWidget);
      expect(find.text('Update the app'), findsNothing);
    });

    testWidgets('Update opens the store and the close button dismisses', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: optional);

      await tester.tap(find.widgetWithText(KezinButton, 'Update'));
      verify(() => appUpdateBloc.add(const AppUpdateEvent.openStoreRequested()))
          .called(1);

      await tester.tap(find.byType(KezinIconButton));
      verify(() => appUpdateBloc.add(const AppUpdateEvent.dismissed()))
          .called(1);
    });

    testWidgets('the banner reads "Try again" after the store failed (A24)', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: optional.copyWith(storeFailed: true));

      expect(find.widgetWithText(KezinButton, 'Try again'), findsOneWidget);
    });

    testWidgets('the tabs keep their state while the banner comes and goes', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      final before = tester.state<State>(find.byType(GuestTabWall).first);

      await emitAppUpdate(tester, optional);
      expect(find.byType(KezinBanner), findsOneWidget);
      expect(
        tester.state<State>(find.byType(GuestTabWall).first),
        same(before),
      );

      await emitAppUpdate(tester, const AppUpdateState());
      expect(find.byType(KezinBanner), findsNothing);
      expect(
        tester.state<State>(find.byType(GuestTabWall).first),
        same(before),
      );
    });

    testWidgets('the banner goes when the update is dismissed', (tester) async {
      await pumpApp(tester, appUpdate: optional);

      await emitAppUpdate(tester, const AppUpdateState());

      expect(find.byType(KezinBanner), findsNothing);
    });

    testWidgets('a mandatory update blocks with only "Update" (AC17, R15)', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitAppUpdate(tester, mandatory);

      expect(find.text('Update the app'), findsOneWidget);
      expect(find.widgetWithText(KezinButton, 'Update'), findsOneWidget);
      expect(find.byType(KezinBanner), findsNothing);

      await tester.tap(find.widgetWithText(KezinButton, 'Update'));
      verify(() => appUpdateBloc.add(const AppUpdateEvent.openStoreRequested()))
          .called(1);
    });

    testWidgets('a mandatory update has no Back', (tester) async {
      await pumpApp(tester, appUpdate: mandatory);

      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('a route and a dialog opened while mandatory stay covered', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );

      showDialog<void>(
        context: navigator.context,
        builder: (_) => const AlertDialog(content: Text('Dialog body')),
      ).ignore();
      navigator
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Pushed page')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();

      expect(find.text('Dialog body').hitTestable(), findsNothing);
      expect(find.text('Pushed page').hitTestable(), findsNothing);
      expect(find.text('Update the app').hitTestable(), findsOneWidget);
    });

    testWidgets('the content beneath is out of semantics and focus', (
      tester,
    ) async {
      ExcludeSemantics semantics() => tester.widget(
        find
            .descendant(
              of: find.byType(MandatoryUpdateOverlay),
              matching: find.byType(ExcludeSemantics),
            )
            .first,
      );
      ExcludeFocus focus() => tester.widget(
        find
            .descendant(
              of: find.byType(MandatoryUpdateOverlay),
              matching: find.byType(ExcludeFocus),
            )
            .first,
      );
      await pumpApp(tester);
      expect(semantics().excluding, isFalse);
      expect(focus().excluding, isFalse);

      await emitAppUpdate(tester, mandatory);

      expect(semantics().excluding, isTrue);
      expect(focus().excluding, isTrue);
    });

    testWidgets('Back does not pop what is beneath', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pumpAndSettle();
      expect(signInRequest.requested.value, isTrue);

      await emitAppUpdate(tester, mandatory);
      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(signInRequest.requested.value, isTrue);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('a mandatory update covers the registration walls and nav', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);

      // The overlay is the topmost layer of the root: a tap where the
      // bottom navigation sits reaches the page, not the bar.
      await tester.tapAt(tester.getCenter(item('Profile')));
      await tester.pumpAndSettle();

      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('"Try again" replaces "Update" after the store failed (A24)', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory.copyWith(storeFailed: true));

      expect(find.widgetWithText(KezinButton, 'Try again'), findsOneWidget);
      expect(find.widgetWithText(KezinButton, 'Update'), findsNothing);
      expect(find.textContaining("couldn't open the store"), findsOneWidget);
    });

    testWidgets('the blocking state clears once the app is up to date', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);

      await emitAppUpdate(tester, const AppUpdateState());

      expect(find.text('Update the app'), findsNothing);
    });
  });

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
      expect(find.text('Loading events'), findsOneWidget);
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(signInRequest.requested.value, isFalse);
    });

    testWidgets('the bar is hidden on a route without showBottomNav and '
        'returns on Back', (tester) async {
      await pumpApp(tester);
      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
      final navigator = Navigator.of(
        tester.element(find.byType(ClientMainNavigationBar)),
      );

      // The tab's own stack: a route with no `showBottomNav` meta.
      final tabNavigator = tester
          .stateList<NavigatorState>(find.byType(Navigator))
          .firstWhere((state) => state != navigator);
      tabNavigator
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Pushed page')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();

      expect(find.text('Pushed page'), findsOneWidget);
      expect(find.byType(ClientMainNavigationBar), findsNothing);

      tabNavigator.pop();
      await tester.pumpAndSettle();

      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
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
      await tester.ensureVisible(find.text('Already have an account? Sign in'));
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pump();

      expect(signInRequests, [
        const SignInRouteContract(
          mode: SignInMode.register,
          pending: PendingDestination.tab(ClientMainTab.notifications),
        ),
        const SignInRouteContract(
          pending: PendingDestination.tab(ClientMainTab.notifications),
        ),
      ]);
    });

    testWidgets('each wall saves its own tab as the pending destination', (
      tester,
    ) async {
      final signInRequests = <SignInRouteContract>[];
      await pumpApp(
        tester,
        registry: ClientRouteRegistry()
          ..register<SignInRouteContract>(signInRequests.add),
      );
      for (final (label, tab) in [
        ('My events', ClientMainTab.myEvents),
        ('Profile', ClientMainTab.profile),
      ]) {
        await tapTab(tester, label);
        await tester.ensureVisible(find.text('Register'));
        await tester.tap(find.text('Register'));
        await tester.pump();
        expect(signInRequests.last.pending, PendingDestination.tab(tab));
      }
    });

    testWidgets('the plus action saves the create_event action', (
      tester,
    ) async {
      final signInRequests = <SignInRouteContract>[];
      await pumpApp(
        tester,
        registry: ClientRouteRegistry()
          ..register<SignInRouteContract>(signInRequests.add),
      );

      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pump();

      expect(signInRequests, [
        const SignInRouteContract(
          pending: PendingAction(type: PendingAction.createEventType),
        ),
      ]);
    });

    testWidgets('a pending tab is selected once the user signs in', (
      tester,
    ) async {
      await pumpApp(tester);
      routeRegistry.open(const SignInRouteContract());
      await tester.pumpAndSettle();

      await emitUser(tester, _signedIn);
      pendingTabs.request(ClientMainTab.notifications);
      await tester.pumpAndSettle();

      expect(
        tester.widget<KezinNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
      expect(pendingTabs.requested.value, isNull);
    });

    testWidgets('a pending tab after a registration wins over the Feed', (
      tester,
    ) async {
      await pumpApp(tester);
      routeRegistry.open(const RegistrationRouteContract());
      await tester.pumpAndSettle();
      await emitUser(tester, const UserState(status: StateStatus.loading()));

      userState = _signedIn;
      userStates.add(_signedIn);
      // The resolver answers after the user appeared, as the coordinator
      // does.
      await tester.pump();
      pendingTabs.request(ClientMainTab.myEvents);
      await tester.pumpAndSettle();

      expect(
        tester.widget<KezinNavigationItem>(item('My events')).selected,
        isTrue,
      );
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
      expect(find.text('Loading events'), findsOneWidget);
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
      expect(find.text('Loading events'), findsOneWidget);
    });
  });

  group('signed in', () {
    testWidgets('My events shows its list, Notifications the center', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      await tapTab(tester, 'My events');
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(find.byType(MyEventsView), findsOneWidget);

      await tapTab(tester, 'Notifications');
      expect(find.byType(KezinRegistrationWall), findsNothing);
      expect(find.byType(NotificationCenterView), findsOneWidget);
    });

    testWidgets('⊕ opens the event creation contract (Story 105.1)', (
      tester,
    ) async {
      final opened = <CreateEventRouteContract>[];
      await pumpApp(
        tester,
        state: _signedIn,
        registry: ClientRouteRegistry()
          ..register<CreateEventRouteContract>(opened.add),
      );

      await tester.tap(find.byType(KezinCreateDestination));
      await tester.pump();

      expect(opened, [const CreateEventRouteContract()]);
      expect(signInRequest.requested.value, isFalse);
    });

    testWidgets('signing out lands on the guest Feed', (tester) async {
      await pumpApp(tester, state: _signedIn);
      await tapTab(tester, 'Notifications');

      await emitUser(tester, _guest);

      expect(find.text('Loading events'), findsOneWidget);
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
    test('DeleteAccountRouteContract opens the deletion flow (102.7)', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      final opened = <DeleteAccountRouteContract>[];
      final registry = buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        openAccountDeletion: opened.add,
      );

      const contract = DeleteAccountRouteContract(
        reason: DeleteAccountReason.consentWithdrawn,
      );
      registry.open(contract);

      expect(opened, [contract]);
    });

    test('DataExportRouteContract opens "Download my data" (102.8)', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      final opened = <DataExportRouteContract>[];
      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        openDataExport: opened.add,
      ).open(const DataExportRouteContract());

      expect(opened, [const DataExportRouteContract()]);
    });

    test('a request opens for a user, the wall for a guest (A18)', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      var signedIn = true;
      final opened = <String>[];
      final walls = <String>[];
      final registry = buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        isSignedIn: () => signedIn,
        openRequest: opened.add,
        openRequestWall: walls.add,
      )..open(const RequestRouteContract('r-1'));
      signedIn = false;
      registry.open(const RequestRouteContract('r-2'));

      expect(opened, ['r-1']);
      expect(walls, ['r-2']);
    });

    test('MyRequestsRouteContract opens the list (102.10)', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      final opened = <MyRequestsRouteContract>[];
      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        openMyRequests: opened.add,
      ).open(const MyRequestsRouteContract());

      expect(opened, hasLength(1));
    });

    test('without an opener the contract is not registered', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);

      final registry = buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
      );

      expect(registry.canOpen(const DeleteAccountRouteContract()), isFalse);
    });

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

    test('a pending intent is saved before the sign-in opens', () async {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      final saved = <PendingIntent>[];
      final gate = Completer<void>();

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        savePendingIntent: (intent) async {
          await gate.future;
          saved.add(intent);
        },
      ).open(
        const SignInRouteContract(
          pending: PendingAction(type: PendingAction.createEventType),
        ),
      );
      expect(request.requested.value, isFalse);

      gate.complete();
      await Future<void>.delayed(Duration.zero);

      expect(saved, [const PendingAction(type: PendingAction.createEventType)]);
      expect(request.requested.value, isTrue);
    });

    test('a failing save still opens the sign-in', () async {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        savePendingIntent: (_) async => throw StateError('disk full'),
      ).open(
        const SignInRouteContract(
          pending: PendingDestination.tab(ClientMainTab.profile),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(request.requested.value, isTrue);
    });

    testWidgets('a hung save still opens the sign-in, once', (tester) async {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      var opened = 0;
      request.requested.addListener(() {
        if (request.requested.value) opened++;
      });

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        savePendingIntent: (_) => Completer<void>().future,
      ).open(
        const SignInRouteContract(
          pending: PendingDestination.tab(ClientMainTab.profile),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(request.requested.value, isFalse);

      await tester.pump(const Duration(seconds: 2));

      expect(request.requested.value, isTrue);
      expect(opened, 1);
    });

    testWidgets('a double tap saves and opens once', (tester) async {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      var saves = 0;
      var opened = 0;
      request.requested.addListener(() {
        if (request.requested.value) opened++;
      });
      final gate = Completer<void>();
      final registry = buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        savePendingIntent: (_) {
          saves++;
          return gate.future;
        },
      );
      const contract = SignInRouteContract(
        pending: PendingDestination.tab(ClientMainTab.profile),
      );

      registry
        ..open(contract)
        ..open(contract);
      gate.complete();
      await tester.pump();

      expect(saves, 1);
      expect(opened, 1);
    });

    test('a plain sign-in saves nothing', () {
      final request = SignInRequest();
      addTearDown(request.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);
      var saves = 0;

      buildClientRouteRegistry(
        request,
        registration,
        openPhoneVerification: () async => true,
        savePendingIntent: (_) async => saves++,
      ).open(const SignInRouteContract());

      expect(saves, 0);
      expect(request.requested.value, isTrue);
    });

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

  group('account states (Story 101.6)', () {
    UserState userWith(UserStatus status, {AccountRestriction? restriction}) =>
        UserState(
          user: User(
            id: 'user-1',
            email: '',
            role: UserRole.user,
            status: status,
            isVerified: true,
            createdAt: DateTime.utc(2026),
            isUserDataUploaded: true,
            restriction: restriction,
          ),
          status: const StateStatus.success(),
        );

    testWidgets('a suspended user sees the restricted state, no shell '
        '(matrix: Suspended)', (tester) async {
      await pumpApp(
        tester,
        state: userWith(
          UserStatus.suspended,
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Repeated no-shows',
            blockedUntil: DateTime(2099, 12, 12, 12),
            appealCaseId: 'case-1',
          ),
        ),
      );

      expect(find.text('Your account is suspended'), findsOneWidget);
      expect(find.text('Repeated no-shows'), findsOneWidget);
      expect(find.text('Suspended until December 12, 2099'), findsOneWidget);
      expect(find.byType(KezinNavigationItem), findsNothing);

      // Appeal opens its contract through the app registry (D5).
      await tester.tap(find.text('Appeal'));
      await tester.pumpAndSettle();
      expect(appeals, [const AppealRouteContract(appealCaseId: 'case-1')]);
    });

    testWidgets('a banned user without details sees the generic reason '
        '(matrix: Banned, restricted at start)', (tester) async {
      await pumpApp(tester, state: userWith(UserStatus.banned));

      expect(find.text('Your account is banned'), findsOneWidget);
      expect(find.text('A moderator restricted your account.'), findsOneWidget);
      expect(find.text('Appeal'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a deletion request and a deleted account see the deletion '
        'state (matrix: Deleted status)', (tester) async {
      await pumpApp(tester, state: userWith(UserStatus.deletionRequested));
      expect(find.text('Account deletion is pending'), findsOneWidget);

      await emitUser(tester, userWith(UserStatus.deleted));
      expect(find.text('Your account has been deleted'), findsOneWidget);
    });

    testWidgets('an active user sees the shell (matrix: Active user)', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      expect(find.byType(KezinNavigationItem), findsWidgets);
      expect(find.text('Your account is suspended'), findsNothing);
    });

    testWidgets('a refused sign-in opens the deletion state over the guest '
        'Feed and Back returns to it (matrix: Deletion at sign-in)', (
      tester,
    ) async {
      await pumpApp(tester);
      routeRegistry.open(const SignInRouteContract());
      await tester.pumpAndSettle();

      routeRegistry.open(
        AccountDeletionRouteContract(dueOn: DateTime(2026, 12, 27)),
      );
      await tester.pumpAndSettle();

      expect(signInRequest.requested.value, isFalse);
      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(
        find.text('It will be deleted on December 27, 2026.'),
        findsOneWidget,
      );
      expect(find.text('Sign out'), findsNothing);

      await tester.tap(find.text('Back to the app'));
      await tester.pumpAndSettle();

      expect(deletionRequest.notice.value, isNull);
      expect(find.text('Account deletion is pending'), findsNothing);
      expect(find.byType(KezinNavigationItem), findsWidgets);
    });

    testWidgets('a leftover deletion notice is cleared when a user signs in', (
      tester,
    ) async {
      await pumpApp(tester);
      deletionRequest.request(dueOn: DateTime(2026, 12, 27));
      await tester.pumpAndSettle();
      expect(find.text('Account deletion is pending'), findsOneWidget);

      await emitUser(tester, _signedIn);

      expect(deletionRequest.notice.value, isNull);
      expect(find.text('Account deletion is pending'), findsNothing);
      expect(find.byType(KezinNavigationItem), findsWidgets);
    });

    test('the deletion contract replaces the sign-in and registration', () {
      final signIn = SignInRequest()..request();
      addTearDown(signIn.dispose);
      final registration = RegistrationRequest()..request();
      addTearDown(registration.dispose);
      final deletion = AccountDeletionRequest();
      addTearDown(deletion.dispose);

      buildClientRouteRegistry(
        signIn,
        registration,
        openPhoneVerification: () async => true,
        accountDeletionRequest: deletion,
      ).open(AccountDeletionRouteContract(dueOn: DateTime(2026, 12, 27)));

      expect(signIn.requested.value, isFalse);
      expect(registration.requested.value, isFalse);
      expect(
        deletion.notice.value,
        AccountDeletionNotice(dueOn: DateTime(2026, 12, 27)),
      );
    });

    test('the appeal has no opener until one is given', () {
      final signIn = SignInRequest();
      addTearDown(signIn.dispose);
      final registration = RegistrationRequest();
      addTearDown(registration.dispose);

      final registry = buildClientRouteRegistry(
        signIn,
        registration,
        openPhoneVerification: () async => true,
      );

      expect(
        registry.canOpen(const AppealRouteContract(appealCaseId: 'case-1')),
        isFalse,
      );
    });
  });

  /// The client shells in light and dark (story 112.4, UX-DR11): the
  /// guest Feed and Profile wall, a user's My events and Notifications, and
  /// the session failure page. The images are generated and compared on
  /// Linux only (see `flutter_test_config.dart`).
  group('shell goldens', () {
    final shell = find.byType(MaterialApp);

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('guest Feed, $theme', (tester) async {
        await pumpApp(tester, dark: dark);
        await expectLater(
          shell,
          matchesGoldenFile('goldens/shell_guest_feed_$theme.png'),
        );
      });

      testWidgets('guest Profile wall, $theme', (tester) async {
        await pumpApp(tester, dark: dark);
        await tapTab(tester, 'Profile');
        await expectLater(
          shell,
          matchesGoldenFile('goldens/shell_guest_profile_$theme.png'),
        );
      });

      testWidgets('signed-in My events, $theme', (tester) async {
        await pumpApp(tester, state: _signedIn, dark: dark);
        await tapTab(tester, 'My events');
        await expectLater(
          shell,
          matchesGoldenFile('goldens/shell_my_events_$theme.png'),
        );
      });

      testWidgets('signed-in Notifications, $theme', (tester) async {
        await pumpApp(tester, state: _signedIn, dark: dark);
        await tapTab(tester, 'Notifications');
        await expectLater(
          shell,
          matchesGoldenFile('goldens/shell_notifications_$theme.png'),
        );
      });

      testWidgets('session failure offline, $theme', (tester) async {
        await pumpApp(tester, dark: dark);
        userState = const UserState(
          status: StateStatus.error(NoConnectionFailure(source: 'test')),
        );
        userStates.add(userState);
        await tester.pump();
        await tester.pump();
        await expectLater(
          shell,
          matchesGoldenFile('goldens/shell_session_offline_$theme.png'),
        );
      });
    }
  });

  test('a route without showBottomNav hides the bar', () {
    final visibility = <bool>[];
    BottomNavVisibilityObserver(onVisibilityChanged: visibility.add).didPush(
      MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
      null,
    );

    expect(visibility, [false]);
  });
}
