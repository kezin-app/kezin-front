import 'dart:async';

import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_debug_overlay.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_desktop_gate.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_users/admin_users.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final ValueNotifier<bool> _showTalkerDock = ValueNotifier<bool>(true);
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final AdminAppRouter _appRouter = AdminAppRouter();
  // No initial event: RootNavigationScreen starts the session check once
  // the desktop gate builds the content. A `401` from `/v1/admin` is
  // handled by the admin Dio and this bloc (refresh, or the session ends).
  late final StaffSessionBloc _sessionBloc = sl<StaffSessionBloc>();
  // What modules use to open each other's screens and to show a count on
  // their sidebar section; modules register theirs when they are built.
  final AdminRouteRegistry _routeRegistry = AdminRouteRegistry();
  final AdminSectionBadges _sectionBadges = AdminSectionBadges();

  @override
  void initState() {
    super.initState();
    // The moderation module opens a case, a case group and an invitation
    // file through the registry. They open inside the mounted shell (only
    // its content changes, the sidebar stays) and Back returns to the queue
    // or to the case the user came from.
    registerAdminModerationRoutes(
      _routeRegistry,
      (path) => unawaited(_appRouter.openInShell(path)),
    );
    // The users module opens a user's profile from a search row, a case or
    // an event the same way.
    registerAdminUsersRoutes(
      _routeRegistry,
      (path) => unawaited(_appRouter.openInShell(path)),
    );
    // The events module opens the staff card of an event, for a case or a
    // profile that links to it.
    registerAdminEventsRoutes(
      _routeRegistry,
      (path) => unawaited(_appRouter.openInShell(path)),
    );
    // The compliance module opens an incident from a staff alert.
    registerAdminComplianceRoutes(
      _routeRegistry,
      (path) => unawaited(_appRouter.openInShell(path)),
    );
    // The metrics module opens the users from Kazakhstan the same way.
    registerAdminAnalyticsRoutes(
      _routeRegistry,
      (path) => unawaited(_appRouter.openInShell(path)),
    );
  }

  @override
  void dispose() {
    _showTalkerDock.dispose();
    unawaited(_navigationBloc.close());
    unawaited(_sessionBloc.close());
    _appRouter.dispose();
    _sectionBadges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _navigationBloc),
      BlocProvider.value(value: _sessionBloc),
      RepositoryProvider.value(value: _routeRegistry),
      RepositoryProvider.value(value: _sectionBadges),
    ],
    child: CoreNavigationListener(
      onAuthenticated: _checkSession,
      onLoggedOut: _signOut,
      onRefreshUser: _checkSession,
      onNavigationError: _handleNavigationError,
      router: _appRouter,
      child: MaterialApp.router(
        builder: (context, child) => AdminDebugOverlay(
          environment: Env.flavor,
          bannerColor: context.kezinColors.primary,
          showTalkerDock: _showTalkerDock,
          talkerEnabled: Env.logging.enabled,
          onOpenTalker: () => _openTalker(context),
          child: AdminDesktopGate(child: child ?? const SizedBox.shrink()),
        ),
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => context.l10n.adminAppTitle,
        routerConfig: _appRouter.config(
          includePrefixMatches: true,
          rebuildStackOnDeepLink: true,
          navigatorObservers: () => [
            TalkerRouteObserver(context.di<Talker>()),
          ],
        ),
        theme: KezinTheme.light(),
        darkTheme: KezinTheme.dark(),
        // Theme and language follow the system (themeMode and locale default).
        localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        localeResolutionCallback: (deviceLocale, supportedLocales) =>
            resolveSupportedLocale(
              deviceLocale,
              supportedLocales,
              fallback: AppLocalizationConfig.defaultLocale,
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

  void _checkSession() =>
      _sessionBloc.add(const StaffSessionEvent.checkRequested());

  void _signOut() =>
      _sessionBloc.add(const StaffSessionEvent.signOutRequested());

  void _handleNavigationError(Object error, StackTrace stackTrace) {
    sl<Talker>().error('Navigation command failed', error, stackTrace);
  }
}
