import 'dart:async';

import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_app/app/localization/app_localization_config.dart';
import 'package:admin_app/src/desktop_gate/admin_desktop_gate.dart';
import 'package:admin_app/src/router/admin_app_router.dart';
import 'package:admin_app/src/router/admin_route_information_provider.dart';
import 'package:admin_app/src/session/session_ended_gate.dart';
import 'package:admin_app/src/unsaved/admin_leave_prompt.dart';
import 'package:admin_app/src/unsaved/admin_leave_rules.dart';
import 'package:admin_app/src/unsaved/leave_warning.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:brand/brand_config.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:talker_flutter/talker_flutter.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final CoreNavigationBloc _navigationBloc = CoreNavigationBloc();
  late final AdminAppRouter _appRouter = AdminAppRouter();
  // No initial event: RootNavigationScreen starts the session check once
  // the desktop gate builds the content. A `401` from `/v1/admin` is
  // handled by the admin Dio and this bloc (refresh, or the session ends).
  late final StaffSessionBloc _sessionBloc = sl<StaffSessionBloc>();
  // What modules use to open each other's screens by path: inside the
  // mounted shell (only its content changes, the sidebar stays), and Back
  // returns to the queue or to the case the user came from.
  late final AdminPathOpener _pathOpener = AdminPathOpener(
    _appRouter.openInShell,
    switchTo: _appRouter.switchInShell,
  );
  // What modules use to show a count on their sidebar section.
  final AdminSectionBadges _sectionBadges = AdminSectionBadges();
  // What the edited forms register with, so their input is not lost unasked.
  late final AdminUnsavedChanges _unsaved = AdminUnsavedChanges(
    ask: _askBeforeLeaving,
  );
  // What names the browser tab after the screen that is shown.
  final AdminDocumentTitle _documentTitle = AdminDocumentTitle();
  late final void Function() _stopLeaveWarning;
  bool _signingOut = false;
  late final RouterConfig<UrlState> _routerConfig = _createRouterConfig();

  @override
  void initState() {
    super.initState();
    _appRouter.unsavedChanges = _unsaved;
    _stopLeaveWarning = warnBeforeLeaving(() => _unsaved.hasUnsaved);
  }

  @override
  void dispose() {
    _stopLeaveWarning();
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
      RepositoryProvider.value(value: _pathOpener),
      RepositoryProvider.value(value: _sectionBadges),
      RepositoryProvider.value(value: _unsaved),
      RepositoryProvider.value(value: _documentTitle),
    ],
    child: CoreNavigationListener(
      onAuthenticated: _checkSession,
      onLoggedOut: () => unawaited(_signOut()),
      onRefreshUser: _checkSession,
      onNavigationError: _handleNavigationError,
      router: _appRouter,
      child: MaterialApp.router(
        builder: (context, child) => DebugOverlay(
          navigatorKey: _appRouter.navigatorKey,
          environment: Env.flavor,
          bannerColor: context.kezinColors.primary,
          talkerEnabled: Env.logging.enabled,
          inspectorEnabled: false,
          child: AdminDesktopGate(
            child: SessionEndedGate(
              navigatorKey: _appRouter.navigatorKey,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        // The screen shown names the tab; a rebuild of the app keeps it.
        onGenerateTitle: (context) {
          _documentTitle.appName = context.l10n.adminAppTitle(
            BrandConfig.appName,
          );
          return _documentTitle.title;
        },
        routerConfig: _routerConfig,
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

  RouterConfig<UrlState> _createRouterConfig() {
    final config = _appRouter.config(
      includePrefixMatches: true,
      deepLinkTransformer: _readAddress,
      // Browser Back, Forward and an edited address move inside the
      // mounted screens (no `rebuildStackOnDeepLink`), so the session
      // is not checked again and the lists keep their state.
      navigatorObservers: () => [
        TalkerRouteObserver(context.di<Talker>()),
        ..._appRouter.navigatorObservers(),
      ],
    );
    final inner = config.routeInformationProvider;
    final addresses = AdminRouteInformationProvider(
      inner ?? (throw StateError('The router has no address provider')),
      isTransient: AdminAppRouter.isTransientAddress,
      beforeLeaving: _beforeLeaving,
    );
    _appRouter.onReplaceAddress = addresses.replaceNextEntry;
    return RouterConfig(
      routeInformationProvider: addresses,
      routeInformationParser: config.routeInformationParser,
      routerDelegate: config.routerDelegate,
      backButtonDispatcher: config.backButtonDispatcher,
    );
  }

  Future<bool> _askBeforeLeaving(AdminLeaveKind kind) async {
    final context = _appRouter.navigatorKey.currentContext;
    return context != null && await AdminLeavePrompt.ask(context, kind);
  }

  /// Browser Back, Forward or a typed address that would lose input.
  Future<bool>? _beforeLeaving(Uri from, Uri to) {
    // Under the sign-in of an ended session the screens stay as they are.
    if (_sessionBloc.state.keepsShell) return null;
    final kind = AdminLeaveRules.of(_unsaved, from, to);
    if (kind == null) return null;
    return _unsaved.confirm(kind).then((go) {
      // A dialog that lost its screen does not stay over the next one.
      if (go && kind == AdminLeaveKind.discard) {
        _appRouter.navigatorKey.currentState?.popUntil(
          (route) => route.settings is Page,
        );
      }
      return go;
    });
  }

  Future<Uri> _readAddress(Uri uri) {
    final session = _sessionBloc.state;
    final signedOut =
        session.status.isSuccess &&
        session.staff == null &&
        !session.keepsShell;
    final read = signedOut ? _appRouter.signedOutAddress(uri) : uri;
    // Sign-in takes over the entry of the screen Back led to.
    if (read != uri) _appRouter.replaceNextAddress();
    return _appRouter.knownAddress(read);
  }

  void _checkSession() =>
      _sessionBloc.add(const StaffSessionEvent.checkRequested());

  /// Everything an explicit sign-out does, whoever asked for it. A session
  /// the server ended does not come here, so this browser keeps its alerts.
  Future<void> _signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      // This browser stops getting pushes for the member signing out. The
      // wait is limited (StaffWebPushBloc.signOutWait).
      await sl<StaffWebPushBloc>().unregisterBeforeSignOut();
    } on Object catch (error, stackTrace) {
      // The server removes the token with the session, so signing out goes on.
      sl<Talker>().error('Push token removal failed', error, stackTrace);
    } finally {
      _signingOut = false;
    }
    if (!mounted) return;
    _sessionBloc.add(const StaffSessionEvent.signOutRequested());
  }

  void _handleNavigationError(Object error, StackTrace stackTrace) {
    sl<Talker>().error('Navigation command failed', error, stackTrace);
  }
}
