import 'dart:async';

import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_debug_overlay.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_desktop_gate.dart';
import 'package:admin_auth/admin_auth.dart';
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
  final ValueNotifier<bool> _showTalkerDock = ValueNotifier<bool>(true);
  late final ApiClientFactory _apiClientFactory = sl<ApiClientFactory>();
  late final Future<void> Function() _unauthorizedHandler = _handleUnauthorized;
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final AdminAppRouter _appRouter = AdminAppRouter();
  // No initial event: RootNavigationScreen starts the session check once
  // the desktop gate builds the content.
  late final SessionBloc _sessionBloc = sl<SessionBloc>();

  @override
  void initState() {
    super.initState();
    _apiClientFactory.registerUnauthorizedHandler(_unauthorizedHandler);
  }

  @override
  void dispose() {
    _apiClientFactory.unregisterUnauthorizedHandler(_unauthorizedHandler);
    _showTalkerDock.dispose();
    unawaited(_navigationBloc.close());
    unawaited(_sessionBloc.close());
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _navigationBloc),
      BlocProvider.value(value: _sessionBloc),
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

  void _checkSession() => _sessionBloc.add(const SessionEvent.checkRequested());

  void _signOut() => _sessionBloc.add(const SessionEvent.signOutRequested());

  Future<void> _handleUnauthorized() async {
    if (mounted) {
      _checkSession();
    }
  }

  void _handleNavigationError(Object error, StackTrace stackTrace) {
    sl<Talker>().error('Navigation command failed', error, stackTrace);
  }
}
