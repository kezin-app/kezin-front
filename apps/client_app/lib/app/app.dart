import 'dart:async';

import 'package:auto_route/auto_route.dart' show DeepLink;
import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_state_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/app_account_deletion_handler.dart';
import 'package:client_app/src/common/presentation/navigation/auth_flow_routes.dart';
import 'package:client_app/src/common/presentation/navigation/incoming_links.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_app/src/common/presentation/navigation/session_end_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/session_start_coordinator.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:core/core.dart';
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
  late final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final ClientAppRouter _appRouter = sl<ClientAppRouter>();
  late final PendingIntentWriter _pendingWriter = sl<PendingIntentWriter>();
  late final PendingTabSelection _pendingTabSelection =
      sl<PendingTabSelection>();
  late final PendingActionRegistry _pendingActions =
      sl<PendingActionRegistry>();
  late final IncomingLinks _incomingLinks = sl<IncomingLinks>();
  late final PhoneVerificationGate _phoneVerificationGate =
      sl<PhoneVerificationGate>();
  late final BeforeFirstJoinGate _beforeFirstJoinGate =
      sl<BeforeFirstJoinGate>();
  late final UserBloc _userBloc = sl<UserBloc>()
    ..add(const UserEvent.refreshUser());

  /// Opens [path] over the current screen.
  void _openPath(String path) => unawaited(_appRouter.pushPath(path));

  late final PendingIntentCoordinator _pendingIntent =
      sl<PendingIntentCoordinator>();
  late final SessionStartCoordinator _sessionStart = SessionStartCoordinator(
    userBloc: _userBloc,
    completeReSignIn: () => _sessionEnd.completeReSignIn(),
    closeFlows: () => AuthFlowRoutes.close(_appRouter),
    closePages: _appRouter.popUntilRoot,
    flowLeft: AuthFlowRoutes.untilLeft,
    tabSelection: _pendingTabSelection,
    resumeIntent: _pendingIntent.resume,
    onError: (error, stackTrace) =>
        sl<Talker>().error('Session start failed', error, stackTrace),
  );
  late final SessionEndCoordinator _sessionEnd = sl<SessionEndCoordinator>();
  late final AccountStateCoordinator _accountState = AccountStateCoordinator(
    userBloc: _userBloc,
    restrictionHolder: sl<AccountRestrictionHolder>(),
    openPath: _openPath,
    closeFlows: () => AuthFlowRoutes.close(_appRouter),
  );

  late final AppUpdateBloc _appUpdateBloc = sl<AppUpdateBloc>();
  late final MaintenanceBloc _maintenanceBloc = sl<MaintenanceBloc>();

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
    _accountState.dispose();
    _sessionEnd.dispose();
    unawaited(_navigationBloc.close());
    unawaited(_appUpdateBloc.close());
    unawaited(_maintenanceBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<CurrentUserReader>.value(
        value: UserBlocCurrentUserReader(_userBloc),
      ),
      RepositoryProvider<PendingIntentWriter>.value(value: _pendingWriter),
      RepositoryProvider<AccountDeletionHandler>.value(value: _accountDeletion),
      RepositoryProvider.value(value: _pendingTabSelection),
      RepositoryProvider.value(value: _pendingActions),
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
      ],
      child: LocaleScope(
        child: AppUpdateScope(
          bloc: _appUpdateBloc,
          child: MaintenanceScope(
            bloc: _maintenanceBloc,
            apiClientFactory: _apiClientFactory,
            child: AppThemeScope(
              builder: (context, themeMode, child) =>
                  BlocBuilder<LocaleBloc, LocaleState>(
                    builder: (context, localeState) => CoreNavigationListener(
                      onAuthenticated: () =>
                          unawaited(_sessionStart.onAuthenticated()),
                      onLoggedOut: _logout,
                      onRefreshUser: () {
                        _userBloc.add(const UserEvent.refreshUser());
                      },
                      onNavigationError: _handleNavigationError,
                      router: _appRouter,
                      child: MaterialApp.router(
                        builder: (context, child) => DebugOverlay(
                          navigatorKey: _appRouter.navigatorKey,
                          bannerColor: context.kezinColors.primary,
                          environment: Env.flavor,
                          // Above the navigator, so nothing it shows escapes
                          // the blocking update state (Story 101.8, D4).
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
                                    // Sends the reports queued offline (Story
                                    // 111.1); its snackbar shows above pages.
                                    child: PendingReportsSync(
                                      signedIn: userState.user != null,
                                      child: child ?? const SizedBox.shrink(),
                                    ),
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
                        supportedLocales:
                            AppLocalizationConfig.supportedLocales,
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
    ),
  );

  void _logout() => unawaited(_sessionEnd.signOut());

  void _handleNavigationError(Object error, StackTrace stackTrace) {
    sl<Talker>().error('Navigation command failed', error, stackTrace);
  }
}
