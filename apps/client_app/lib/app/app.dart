import 'dart:async';

import 'package:auto_route/auto_route.dart' show DeepLink;
import 'package:client_app/app/theme/app_theme_scope.dart';
import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/account_state_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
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
import 'package:client_app/src/common/presentation/navigation/session_end_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/settled_user.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/widgets/app_update_scope.dart';
import 'package:client_app/src/common/presentation/widgets/maintenance_overlay.dart';
import 'package:client_app/src/common/presentation/widgets/maintenance_scope.dart';
import 'package:client_app/src/common/presentation/widgets/mandatory_update_overlay.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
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

class _AppState extends State<App> {
  final ValueNotifier<bool> _showTalkerDock = ValueNotifier<bool>(true);
  late final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final ClientAppRouter _appRouter = ClientAppRouter();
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
    openCase: _openReportCase,
    openAppeal: (contract) async =>
        (await _appRouter.push<bool>(AppealFormRoute(contract: contract))) ??
        false,
  );

  late final ClientRouteRegistry _routeRegistry = buildClientRouteRegistry(
    _signInRequest,
    _registrationRequest,
    openPhoneVerification: _openPhoneVerification,
    openRiskAcknowledgment: _openRiskAcknowledgment,
    accountDeletionRequest: _accountDeletionRequest,
    openAppeal: _openAppeal,
    openReportCase: _openReportCase,
    openModerationDecision: _openModerationDecision,
    openAutomatedDecision: _openAutomatedDecision,
    openBlock: _openBlock,
    openBlockedUsers: _openBlockedUsers,
    isSignedIn: () => _userBloc.state.user != null,
    openPublicProfile: _openPublicProfile,
    openProfileWall: _openProfileWall,
    openAccountDeletion: _openAccountDeletion,
    openDataExport: _openDataExport,
    openRequest: _openRequest,
    openRequestWall: _openRequestWall,
    openMyRequests: _openMyRequests,
    openEvent: _openEvent,
    openChat: _openChat,
    openNotificationSettings: _openNotificationSettings,
    openCreateEvent: _openCreateEvent,
    openDuplicateEvent: _openDuplicateEvent,
    openReport: _openReport,
    openGuestComplaint: _openGuestComplaint,
    openEventQr: _openEventQr,
    openEventScanner: _openEventScanner,
    openEventCheckOff: _openEventCheckOff,
    openPrivateLink: _openPrivateLink,
    openPrivateInvite: _openPrivateInvite,
    openInviteUsers: _openInviteUsers,
    savePendingIntent: (intent) async {
      final result = await sl<SavePendingIntentUseCase>()(intent);
      result.fold(
        (failure) => sl<Talker>().error('Pending intent not saved: $failure'),
        (_) {},
      );
    },
    onSaveError: (error, stackTrace) =>
        sl<Talker>().error('Pending intent save failed', error, stackTrace),
  );

  /// Kezin links opened by the platform (Story 103.8); held until the user
  /// is settled.
  late final IncomingLinks _incomingLinks = IncomingLinks(
    router: buildLinkRouter(),
    open: _routeRegistry.open,
    onError: (error, stackTrace) =>
        sl<Talker>().error('Link not opened', error, stackTrace),
  );
  late final PhoneVerificationGate _phoneVerificationGate =
      ClientPhoneVerificationGate(
        currentUser: () => settledUser(_userBloc),
        routes: _routeRegistry,
      );

  /// The checks before the first join or publication (Story 104.1): the
  /// phone check, then the risk acknowledgment.
  late final BeforeFirstJoinGate _beforeFirstJoinGate =
      ClientBeforeFirstJoinGate(
        EnsureBeforeFirstJoinUseCase(
          phoneGate: _phoneVerificationGate,
          getState: sl<GetRiskAcknowledgmentUseCase>(),
          prompt: ClientRiskAcknowledgmentPrompt(routes: _routeRegistry),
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
    routes: _routeRegistry,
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
  );
  late final AccountStateCoordinator _accountState = AccountStateCoordinator(
    userBloc: _userBloc,
    restrictionHolder: sl<AccountRestrictionHolder>(),
    deletionRequest: _accountDeletionRequest,
    signInRequest: _signInRequest,
    registrationRequest: _registrationRequest,
  );
  late final AppUpdateBloc _appUpdateBloc = sl<AppUpdateBloc>();
  late final MaintenanceBloc _maintenanceBloc = sl<MaintenanceBloc>();
  late final LocaleBloc _localeBloc = sl<LocaleBloc>()
    ..add(
      LocaleEvent.started(
        deviceLanguageCode:
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    );

  /// Pushes the flow; once it ends as verified the refreshed user is
  /// awaited, so the next gate call sees the verified phone.
  Future<bool?> _openPhoneVerification() async {
    final verified = await _appRouter.push<bool>(
      const PhoneVerificationWrapperRoute(),
    );
    if (verified ?? false) await settledUser(_userBloc, refresh: true);
    return verified;
  }

  /// Pushes the acknowledgment; it pops with true once accepted.
  Future<bool?> _openRiskAcknowledgment(AcknowledgmentKind kind) =>
      _appRouter.push<bool>(RiskAcknowledgmentRoute(kind: kind));

  /// A signed-in viewer sees the public profile. The wall a guest met before
  /// signing in is dropped first, so Back leaves the profile for the screen
  /// the guest came from (Story 102.2, D2).
  void _openPublicProfile(String userId) {
    _appRouter.removeWhere((route) => route.name == ProfileWallRoute.name);
    unawaited(_appRouter.push(PublicProfileRoute(userId: userId)));
  }

  /// A signed-in user sees the request; the wall a guest met before signing
  /// in is dropped first, so Back leaves the request (Story 102.10, A18).
  void _openRequest(String requestId) {
    _appRouter.removeWhere((route) => route.name == RequestWallRoute.name);
    unawaited(_appRouter.push(RequestDetailRoute(requestId: requestId)));
  }

  /// A guest meets the registration wall; no request is loaded.
  void _openRequestWall(String requestId) =>
      unawaited(_appRouter.push(RequestWallRoute(requestId: requestId)));

  void _openMyRequests(MyRequestsRouteContract contract) =>
      unawaited(_appRouter.push(const MyRequestsRoute()));

  /// The page of an event, for guests and users alike (Story 103.2, D5).
  void _openEvent(String eventId) =>
      unawaited(_appRouter.push(EventPageRoute(eventId: eventId)));

  /// The chat of an event, for a signed-in user (Story 109.1).
  void _openChat(String eventId) =>
      unawaited(_appRouter.push(ChatRoute(eventId: eventId)));

  /// The notification settings (Story 110.4).
  void _openNotificationSettings() =>
      unawaited(_appRouter.push(const NotificationSettingsRoute()));

  /// The Organizer's QR code of an event (Story 108.1).
  void _openEventQr(String eventId) =>
      unawaited(_appRouter.push(EventQrRoute(eventId: eventId)));

  /// «Кто был» of the Organizer's event (Story 108.4).
  void _openEventCheckOff(String eventId) =>
      unawaited(_appRouter.push(CheckOffRoute(eventId: eventId)));

  /// The in-app scanner of an event for the signed-in user (Story 108.2); a
  /// scan made offline is queued under that user's id.
  void _openEventScanner(String eventId) {
    final user = _userBloc.state.user;
    if (user == null) return;
    unawaited(
      _appRouter.push(ScannerRoute(eventId: eventId, userId: user.id)),
    );
  }

  /// The event form of the signed-in user (Story 105.1, D2); the Draft on
  /// the device belongs to that user.
  void _openCreateEvent(CreateEventRouteContract contract) {
    final user = _userBloc.state.user;
    if (user == null) return;
    unawaited(
      _appRouter.push(
        EventEditorRoute(ownerId: user.id, placeId: contract.placeId),
      ),
    );
  }

  /// "Invite" of an event (Story 106.4).
  void _openInviteUsers(String eventId) =>
      unawaited(_appRouter.push(InviteUsersRoute(eventId: eventId)));

  /// The complaint channel of a guest (Story 111.2); only an event and Kezin
  /// itself can be reported without an account.
  void _openGuestComplaint(ReportRouteContract contract) =>
      unawaited(_appRouter.push(GuestComplaintRoute(contract: contract)));

  /// A private link (Story 106.3); a guest joins through sign-in.
  void _openPrivateInvite(String token) => unawaited(
    _appRouter.push(
      PrivateInviteRoute(
        token: token,
        isGuest: _userBloc.state.user == null,
      ),
    ),
  );

  /// The report form (Story 111.1).
  void _openReport(ReportRouteContract contract) =>
      unawaited(_appRouter.push(ReportFormRoute(contract: contract)));

  /// «Ссылка-приглашение» of a Private Event (Story 106.1).
  void _openPrivateLink(String eventId) =>
      unawaited(_appRouter.push(PrivateLinkRoute(eventId: eventId)));

  /// The creation form with a copy of an own event (Story 105.7): it replaces
  /// the Draft of the signed-in user.
  void _openDuplicateEvent(DuplicateEventRouteContract contract) {
    final user = _userBloc.state.user;
    if (user == null) return;
    unawaited(
      _appRouter.push(
        EventEditorRoute(ownerId: user.id, duplicateOf: contract.eventId),
      ),
    );
  }

  /// "Download my data" (Story 102.8).
  void _openDataExport(DataExportRouteContract contract) =>
      unawaited(_appRouter.push(const DataExportRoute()));

  /// The deletion flow (Story 102.7): the consequences, then the
  /// confirmation. A requested deletion ends the session on the server, so
  /// the tokens go, the flow closes and the deletion-pending state shows
  /// (BRQ-01 A19).
  void _openAccountDeletion(DeleteAccountRouteContract contract) => unawaited(
    _appRouter.push(
      DeleteAccountRoute(
        reason: contract.reason,
        onRequested: (dueOn) => unawaited(_onDeletionRequested(dueOn)),
      ),
    ),
  );

  Future<void> _onDeletionRequested(DateTime dueOn) async {
    try {
      await sl<TokenStorage>().clearTokens();
    } on Object catch (error, stackTrace) {
      sl<Talker>().error('Tokens not cleared', error, stackTrace);
    }
    _appRouter.removeWhere((route) => route.name == DeleteAccountRoute.name);
    _accountState.handle(AccountDeletionPendingReport(dueOn: dueOn));
  }

  /// A guest meets the registration wall; no profile request is made.
  void _openProfileWall(String userId) =>
      unawaited(_appRouter.push(ProfileWallRoute(userId: userId)));

  /// The appeal form of a decision (Story 111.3).
  void _openAppeal(AppealRouteContract contract) =>
      unawaited(_appRouter.push(AppealFormRoute(contract: contract)));

  /// The block confirmation (Story 111.4).
  void _openBlock(BlockRouteContract contract) =>
      unawaited(_appRouter.push(BlockConfirmationRoute(contract: contract)));

  void _openBlockedUsers() =>
      unawaited(_appRouter.push(const BlockedUsersRoute()));

  void _openReportCase(String caseId) =>
      unawaited(_appRouter.push(ReportCaseRoute(caseId: caseId)));

  void _openModerationDecision(String decisionId) => unawaited(
    _appRouter.push(ModerationDecisionRoute(decisionId: decisionId)),
  );

  /// The notice of an automated measure (Story 111.6).
  void _openAutomatedDecision(String decisionId) => unawaited(
    _appRouter.push(AutomatedDecisionRoute(decisionId: decisionId)),
  );

  @override
  void initState() {
    super.initState();
    registerPendingActions(_pendingActions, _routeRegistry);
    _reportOutbox.start();
    // The publication of an event runs the checks before a first
    // publication through the same gate as the join (Story 105.4).
    if (!sl.isRegistered<BeforeFirstJoinGate>()) {
      sl.registerSingleton<BeforeFirstJoinGate>(_beforeFirstJoinGate);
    }
    _sessionEnd.bind(_apiClientFactory);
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

  @override
  void dispose() {
    _reportOutbox.dispose();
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
      RepositoryProvider.value(value: _routeRegistry),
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
                                onOpen: (contract) => _incomingLinks.open(
                                  openableNotificationRoute(
                                    contract,
                                    _routeRegistry.canOpen,
                                  ),
                                ),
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
