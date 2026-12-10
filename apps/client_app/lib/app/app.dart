import 'dart:async';

import 'package:auto_route/auto_route.dart' show DeepLink;
import 'package:client_app/app/theme/app_theme_scope.dart';
import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_route_guard.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/account_state_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/app_account_deletion_handler.dart';
import 'package:client_app/src/common/presentation/navigation/auth_flow_presenter.dart';
import 'package:client_app/src/common/presentation/navigation/build_link_router.dart';
import 'package:client_app/src/common/presentation/navigation/incoming_links.dart';
import 'package:client_app/src/common/presentation/navigation/onboarding_launcher.dart';
import 'package:client_app/src/common/presentation/navigation/pending_actions.dart';
import 'package:client_app/src/common/presentation/navigation/pending_intent_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/pending_intent_wiring.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/report_outbox.dart';
import 'package:client_app/src/common/presentation/navigation/request_actions.dart';
import 'package:client_app/src/common/presentation/navigation/save_pending_intent_writer.dart';
import 'package:client_app/src/common/presentation/navigation/session_end_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/settled_user.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/navigation/user_bloc_current_user_reader.dart';
import 'package:client_app/src/common/presentation/widgets/app_update_scope.dart';
import 'package:client_app/src/common/presentation/widgets/maintenance_overlay.dart';
import 'package:client_app/src/common/presentation/widgets/maintenance_scope.dart';
import 'package:client_app/src/common/presentation/widgets/mandatory_update_overlay.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show unit;
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  final ValueNotifier<bool> _showTalkerDock = ValueNotifier<bool>(true);
  late final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final ClientAppRouter _appRouter = ClientAppRouter(
    routeGuard: ClientAppRouteGuard(
      isSignedIn: () => _userBloc.state.user != null,
      isPhoneVerified: () => _userBloc.state.user?.isVerified ?? false,
      signInRequest: _signInRequest,
      registrationRequest: _registrationRequest,
      accountDeletionRequest: _accountDeletionRequest,
      pendingWriter: _pendingWriter,
      profileWallName: ProfileWallRoute.name,
      requestWallName: RequestWallRoute.name,
      accountStatus: () => _userBloc.state.user?.status,
    ),
  );

  /// Writes the pending intent of a guest before the sign-in flow opens
  /// (Story 101.7, D3).
  late final PendingIntentWriter _pendingWriter = SavePendingIntentWriter(
    save: (intent) async {
      final result = await sl<SavePendingIntentUseCase>()(intent);
      result.fold(
        (failure) => sl<Talker>().error('Pending intent not saved: $failure'),
        (_) {},
      );
    },
    onError: (error, stackTrace) =>
        sl<Talker>().error('Pending intent save failed', error, stackTrace),
  );

  /// Opens [path] over the current screen.
  void _openPath(String path) => unawaited(_appRouter.pushPath(path));
  final SignInRequest _signInRequest = SignInRequest();
  final RegistrationRequest _registrationRequest = RegistrationRequest();
  final AccountDeletionRequest _accountDeletionRequest =
      AccountDeletionRequest();

  final PendingTabSelection _pendingTabSelection = PendingTabSelection();

  /// Epics 104-111 register the handlers of their pending actions here
  /// (Story 101.7, D5).
  final PendingActionRegistry _pendingActions = PendingActionRegistry();

  /// The actions a request offers; Epics 104 and 111 register theirs
  /// (Story 102.10).
  late final RequestActionRegistry _requestActions = buildRequestActionRegistry(
    downloadExport: sl<OpenDataExportUseCase>().call,
    cancelJoinRequest: (eventId) async => (await sl<CancelJoinRequestUseCase>()(
      EventIdParams(eventId),
    )).map((_) => unit),
    openCase: (caseId) => _openPath(ClientSafetyPaths.reportCaseOf(caseId)),
    openAppeal: (path) async =>
        (await _appRouter.pushPath<bool>(path)) ?? false,
  );

  /// Kezin links opened by the platform (Story 103.8); held until the user
  /// is settled.
  late final IncomingLinks _incomingLinks = IncomingLinks(
    router: buildLinkRouter(),
    open: _openPath,
    onError: (error, stackTrace) =>
        sl<Talker>().error('Link not opened', error, stackTrace),
  );
  late final PhoneVerificationGate _phoneVerificationGate =
      ClientPhoneVerificationGate(
        currentUser: () => settledUser(_userBloc),
        openPath: _openPhoneVerification,
      );

  /// The checks before the first join or publication (Story 104.1): the
  /// phone check, then the risk acknowledgment.
  late final BeforeFirstJoinGate _beforeFirstJoinGate =
      ClientBeforeFirstJoinGate(
        EnsureBeforeFirstJoinUseCase(
          phoneGate: _phoneVerificationGate,
          getState: sl<GetRiskAcknowledgmentUseCase>(),
          prompt: ClientRiskAcknowledgmentPrompt(
            openPath: (path) => _appRouter.pushPath<bool>(path),
          ),
        ),
      );
  late final UserBloc _userBloc = sl<UserBloc>()
    ..add(const UserEvent.refreshUser());

  /// Reports made without a network, sent when it is back (Story 111.1).
  late final ReportOutbox _reportOutbox = ReportOutbox(
    isSignedIn: () => _userBloc.state.user != null,
    flush: () async =>
        (await sl<FlushPendingReportsUseCase>()(
          const NoParams(),
        )).fold(
          (_) => const [],
          (receipts) => [for (final r in receipts) r.caseNumber],
        ),
    onSent: (numbers) {
      final context = _appRouter.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      for (final number in numbers) {
        KezinSnackbar.show(
          context,
          message: ClientSafetyLocalizations.of(
            context,
          ).reportQueuedSentSnackbar(number),
        );
      }
    },
  );
  late final PendingIntentCoordinator _pendingIntent = PendingIntentCoordinator(
    userBloc: _userBloc,
    resolveUseCase: sl<ResolvePendingIntentUseCase>(),
    clearUseCase: sl<ClearPendingIntentUseCase>(),
    handlers: _pendingActions,
    openPath: _openPath,
    flowClosed: () => _authFlowPresenter.closed(),
    tabSelection: _pendingTabSelection,
    context: () => _appRouter.navigatorKey.currentContext,
    onError: (error, stackTrace) =>
        sl<Talker>().error('Pending route failed', error, stackTrace),
  );
  late final PendingIntentWiring _pendingWiring = PendingIntentWiring(
    coordinator: _pendingIntent,
    completeReSignIn: () => _sessionEnd.completeReSignIn(),
  );
  late final SessionEndCoordinator _sessionEnd = SessionEndCoordinator(
    userBloc: _userBloc,
    signInRequest: _signInRequest,
    context: () => _appRouter.navigatorKey.currentContext,
    restrictionHolder: sl<AccountRestrictionHolder>(),
    onOtherAccountSignedIn: () => _pendingWiring.onOtherAccountSignedIn(),
    onGuestMode: _appRouter.popUntilRoot,
  );
  late final AccountStateCoordinator _accountState = AccountStateCoordinator(
    userBloc: _userBloc,
    restrictionHolder: sl<AccountRestrictionHolder>(),
    deletionRequest: _accountDeletionRequest,
    signInRequest: _signInRequest,
    registrationRequest: _registrationRequest,
  );

  /// Shows the sign-in flow above a page pushed over the root; created in
  /// [initState], so it listens to the requests from the start.
  late final AuthFlowPresenter _authFlowPresenter;
  late final AppUpdateBloc _appUpdateBloc = sl<AppUpdateBloc>();
  late final MaintenanceBloc _maintenanceBloc = sl<MaintenanceBloc>();
  late final LocaleBloc _localeBloc = sl<LocaleBloc>()
    ..add(
      LocaleEvent.started(
        deviceLanguageCode:
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    );

  /// Pushes the phone verification; once it ends as verified the refreshed
  /// user is awaited, so the next gate call sees the verified phone.
  Future<bool?> _openPhoneVerification(String path) async {
    final verified = await _appRouter.pushPath<bool>(path);
    if (verified ?? false) await settledUser(_userBloc, refresh: true);
    return verified;
  }

  /// A requested deletion ends the session on the server, so the tokens go,
  /// the flow closes and the deletion-pending state shows (BRQ-01 A19).
  late final AccountDeletionHandler _accountDeletion =
      AppAccountDeletionHandler(
        clearTokens: () async {
          try {
            await sl<TokenStorage>().clearTokens();
          } on Object catch (error, stackTrace) {
            sl<Talker>().error('Tokens not cleared', error, stackTrace);
          }
        },
        closeFlow: () => _appRouter.removeWhere(
          (route) => route.name == DeleteAccountRoute.name,
        ),
        report: (dueOn) =>
            _accountState.handle(AccountDeletionPendingReport(dueOn: dueOn)),
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    registerPendingActions(_pendingActions, _openPath);
    _reportOutbox.start();
    // The publication of an event runs the checks before a first
    // publication through the same gate as the join (Story 105.4).
    if (!sl.isRegistered<BeforeFirstJoinGate>()) {
      sl.registerSingleton<BeforeFirstJoinGate>(_beforeFirstJoinGate);
    }
    _sessionEnd.bind(_apiClientFactory);
    _authFlowPresenter = AuthFlowPresenter(
      router: _appRouter,
      signInRequest: _signInRequest,
      registrationRequest: _registrationRequest,
    );
    _accountState.bind(_apiClientFactory);
    // A link of a cold start opens once the user is known (Story 103.8).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_markLinksReady()),
    );
    // The optional guest onboarding at the first launch (Story 103.1).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(
        OnboardingLauncher(
          isDue: () async => (await sl<ShouldShowOnboardingUseCase>()(
            const NoParams(),
          )).getOrElse(() => false),
          isGuest: () async => await settledUser(_userBloc) == null,
          open: () => unawaited(_appRouter.push(const OnboardingRoute())),
        ).run(),
      ),
    );
  }

  Future<void> _markLinksReady() async {
    try {
      await settledUser(_userBloc);
    } on Object catch (error, stackTrace) {
      sl<Talker>().error('User not settled for links', error, stackTrace);
    }
    _incomingLinks.markReady();
  }

  // The app's language may have been changed in the system settings while
  // the app was open or in the background: the choice is read again.
  @override
  void didChangeLocales(List<Locale>? locales) => _readLanguageAgain();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _readLanguageAgain();
  }

  void _readLanguageAgain() {
    if (_localeBloc.isClosed) return;
    _localeBloc.add(
      LocaleEvent.started(
        deviceLanguageCode:
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reportOutbox.dispose();
    _authFlowPresenter.dispose();
    _accountState.dispose();
    _sessionEnd.dispose();
    _showTalkerDock.dispose();
    _signInRequest.dispose();
    _registrationRequest.dispose();
    _accountDeletionRequest.dispose();
    _pendingTabSelection.dispose();
    unawaited(_navigationBloc.close());
    unawaited(_userBloc.close());
    unawaited(_localeBloc.close());
    unawaited(_appUpdateBloc.close());
    unawaited(_maintenanceBloc.close());
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: _signInRequest),
      RepositoryProvider.value(value: _registrationRequest),
      RepositoryProvider.value(value: _accountDeletionRequest),
      RepositoryProvider<CurrentUserReader>.value(
        value: UserBlocCurrentUserReader(_userBloc),
      ),
      RepositoryProvider<PendingIntentWriter>.value(value: _pendingWriter),
      RepositoryProvider<AccountDeletionHandler>.value(
        value: _accountDeletion,
      ),
      RepositoryProvider.value(value: _pendingTabSelection),
      RepositoryProvider.value(value: _pendingActions),
      RepositoryProvider.value(value: _requestActions),
      RepositoryProvider<PhoneVerificationGate>.value(
        value: _phoneVerificationGate,
      ),
      RepositoryProvider<BeforeFirstJoinGate>.value(
        value: _beforeFirstJoinGate,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _navigationBloc),
        BlocProvider.value(value: _userBloc),
        BlocProvider.value(value: _localeBloc),
      ],
      child: AppUpdateScope(
        bloc: _appUpdateBloc,
        child: MaintenanceScope(
          bloc: _maintenanceBloc,
          apiClientFactory: _apiClientFactory,
          child: AppThemeScope(
            builder: (context, themeMode, child) =>
                BlocBuilder<LocaleBloc, LocaleState>(
                  builder: (context, localeState) => CoreNavigationListener(
                    onAuthenticated: _pendingWiring.onAuthenticated,
                    onLoggedOut: _logout,
                    onRefreshUser: () {
                      _userBloc.add(const UserEvent.refreshUser());
                    },
                    onNavigationError: _handleNavigationError,
                    router: _appRouter,
                    child: MaterialApp.router(
                      builder: (context, child) => DebugOverlay(
                        showTalkerDock: _showTalkerDock,
                        onOpenTalker: () => _openTalker(context),
                        bannerColor: context.kezinColors.primary,
                        environment: Env.flavor,
                        // Above the navigator, so nothing it shows escapes the
                        // blocking update state (Story 101.8, D4).
                        // The maintenance state sits below it: a mandatory
                        // update wins (Story 101.9).
                        child: MandatoryUpdateOverlay(
                          child: MaintenanceOverlay(
                            // Sends the scans queued offline (Story 108.2).
                            child: BlocBuilder<UserBloc, UserState>(
                              buildWhen: (previous, next) =>
                                  previous.user?.id != next.user?.id,
                              builder: (context, userState) => PushHost(
                                signedIn: userState.user != null,
                                onOpen: _incomingLinks.open,
                                child: PendingScanSync(
                                  userId: userState.user?.id,
                                  child: child ?? const SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      debugShowCheckedModeBanner: false,
                      routerConfig: _appRouter.config(
                        deepLinkTransformer: (uri) async =>
                            _incomingLinks.observe(uri),
                        // A link the router cannot match (every Kezin link:
                        // `IncomingLinks` opens it) starts the app normally.
                        deepLinkBuilder: (link) =>
                            link.isValid ? link : DeepLink.defaultPath,
                        navigatorObservers: () => [
                          TalkerRouteObserver(context.di<Talker>()),
                        ],
                      ),
                      theme: KezinTheme.light(),
                      darkTheme: KezinTheme.dark(),
                      themeMode: themeMode,
                      localizationsDelegates:
                          AppLocalizationConfig.appLocalizationsDelegates,
                      supportedLocales: AppLocalizationConfig.supportedLocales,
                      locale: switch (localeState.languageCode) {
                        final String languageCode => Locale(languageCode),
                        null => null,
                      },
                      localeResolutionCallback:
                          (deviceLocale, supportedLocales) =>
                              resolveSupportedLocale(
                                deviceLocale,
                                supportedLocales,
                                fallback: AppLocalizationConfig.defaultLocale,
                              ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    ),
  );

  Future<void> _openTalker(BuildContext context) async {
    _showTalkerDock.value = false;
    try {
      await _appRouter.navigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          // talker_flutter still builds on the in-framework Material library.
          // ignore: deprecated_member_use, temporary bridge until talker_flutter migrates to material_ui.
          builder: (_) => MaterialUiCompatibilityBridge(
            child: TalkerScreen(talker: context.di<Talker>()),
          ),
          settings: const RouteSettings(name: 'TalkerScreen'),
        ),
      );
    } finally {
      _showTalkerDock.value = true;
    }
  }

  void _logout() {
    unawaited(_pendingWiring.onLoggedOut(_logoutAndRefreshSession));
  }

  Future<void> _logoutAndRefreshSession() async {
    _userBloc.add(const UserEvent.logout());
  }

  void _handleNavigationError(Object error, StackTrace stackTrace) {
    sl<Talker>().error('Navigation command failed', error, stackTrace);
  }
}
