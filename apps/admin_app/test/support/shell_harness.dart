import 'dart:async';

import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_api/admin_api.dart' show AdminApiPackageModule;
import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_app/app/localization/app_localization_config.dart';
import 'package:admin_app/src/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/router/admin_app_router.dart';
import 'package:admin_app/src/session/session_ended_gate.dart';
import 'package:admin_app/src/unsaved/admin_leave_prompt.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:brand/brand_config.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

class MockStaffSessionBloc extends Mock implements StaffSessionBloc {}

class MockCoreNavigationBloc extends Mock implements CoreNavigationBloc {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

/// The staff the use cases of the modules read through the contract; the
/// harness sets it when a role signs in, since the mocked session bloc does
/// not feed the real session store.
class HarnessStaffSession implements AdminStaffSessionContract {
  AdminCurrentStaff? staff;

  @override
  AdminCurrentStaff? get currentStaff => staff;

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      const Stream<AdminCurrentStaff?>.empty();
}

/// The ids of the staff the fake reports data sources know, by role.
String fakeStaffId(AdminStaffRole role) => switch (role) {
  AdminStaffRole.superAdmin => 'fake-staff-super_admin',
  AdminStaffRole.admin => 'fake-staff-admin',
  AdminStaffRole.moderator => 'fake-staff-moderator',
  AdminStaffRole.support => 'fake-staff-support',
};

StaffMember staffOf(AdminStaffRole role, {String? id}) => StaffMember(
  userId: id ?? 'staff-${role.name}',
  email: '${role.name}@example.test',
  displayName: 'Staff ${role.name}',
  role: role,
  isEmergency: false,
);

/// The address of [section] in the shell.
String sectionPath(AdminSection section) =>
    '${AdminAppNavigationPaths.home}/${section.segment}';

/// The admin shell under the real router, with a mocked staff session the
/// test drives with [emit].
class ShellHarness {
  ShellHarness._();

  late final MockStaffSessionBloc sessionBloc;
  late final StreamController<StaffSessionState> _states;
  late final MockCoreNavigationBloc navigation;
  final AdminSectionBadges badges = AdminSectionBadges();
  final HarnessStaffSession session = HarnessStaffSession();
  late final AdminAppRouter router;

  late AdminUnsavedChanges unsaved;
  late AdminDocumentTitle documentTitle;

  /// What the app provides: opens a path inside the mounted shell.
  late final AdminPathOpener pathOpener;

  static Future<ShellHarness> create({StaffWebPushGateway? webPush}) async {
    registerFallbackValue(const StaffSessionEvent.checkRequested());
    registerFallbackValue(const CoreNavigationEvent.loggedOut());
    await sl.reset();
    sl.registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider());
    final gh = GetItHelper(sl);
    await AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
    await registerAdminAuthFakes(sl);

    final harness = ShellHarness._()
      .._states = StreamController<StaffSessionState>.broadcast()
      ..sessionBloc = MockStaffSessionBloc()
      ..navigation = MockCoreNavigationBloc();
    var state = const StaffSessionState();
    when(() => harness.sessionBloc.state).thenAnswer((_) => state);
    when(
      () => harness.sessionBloc.stream,
    ).thenAnswer((_) => harness._states.stream);
    when(harness.sessionBloc.close).thenAnswer((_) async {});
    harness._states.stream.listen((next) => state = next);
    if (sl.isRegistered<AdminStaffSessionContract>()) {
      await sl.unregister<AdminStaffSessionContract>();
    }
    sl.registerSingleton<AdminStaffSessionContract>(harness.session);
    // The modules built after this read the signed-in staff of the harness
    // (their fake servers check the role), not the one of admin_auth.
    await AdminEventsPackageModule().init(gh);
    await AdminModerationPackageModule().init(gh);
    await AdminCompliancePackageModule().init(gh);
    await AdminAnalyticsPackageModule().init(gh);
    await AdminUsersPackageModule().init(gh);
    // Off the web the module's own gateway reports an unsupported browser.
    if (webPush != null) {
      await sl.unregister<StaffWebPushGateway>();
      sl.registerSingleton<StaffWebPushGateway>(webPush);
    }
    await AdminPlacesPackageModule().init(gh);
    // The app registers only real data sources; the harness swaps in the
    // seeded fakes before anything resolves them.
    await registerAdminEventsFakes(sl);
    await registerAdminModerationFakes(sl);
    await registerAdminComplianceFakes(sl);
    await registerAdminAnalyticsFakes(sl);
    await registerAdminUsersFakes(sl);
    await registerAdminPlacesFakes(sl);
    when(() => harness.navigation.state).thenReturn(
      const CoreNavigationState(),
    );
    when(
      () => harness.navigation.stream,
    ).thenAnswer((_) => const Stream<CoreNavigationState>.empty());
    when(harness.navigation.close).thenAnswer((_) async {});
    return harness;
  }

  /// Opens the app at [initialPath] on a 1280 x 900 desktop window, in
  /// [locale]. With [fromAddressBar] the path is what the browser reports,
  /// as on a fresh load of that address.
  Future<void> pump(
    WidgetTester tester, {
    String? initialPath,
    Size size = const Size(1280, 900),
    Locale locale = const Locale('en'),
    bool fromAddressBar = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (fromAddressBar && initialPath != null) {
      tester.platformDispatcher.defaultRouteNameTestValue = initialPath;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    }
    router = AdminAppRouter();
    addTearDown(router.dispose);
    unsaved = AdminUnsavedChanges(
      ask: (kind) async {
        final context = router.navigatorKey.currentContext;
        return context != null && await AdminLeavePrompt.ask(context, kind);
      },
    );
    router.unsavedChanges = unsaved;
    documentTitle = AdminDocumentTitle();
    pathOpener = AdminPathOpener(
      router.openInShell,
      switchTo: router.switchInShell,
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<StaffSessionBloc>.value(value: sessionBloc),
          BlocProvider<CoreNavigationBloc>.value(value: navigation),
          RepositoryProvider.value(value: pathOpener),
          RepositoryProvider.value(value: badges),
          RepositoryProvider.value(value: unsaved),
          RepositoryProvider.value(value: documentTitle),
        ],
        child: MaterialApp.router(
          builder: (context, child) => SessionEndedGate(
            navigatorKey: router.navigatorKey,
            child: child ?? const SizedBox.shrink(),
          ),
          theme: KezinTheme.light(),
          locale: locale,
          onGenerateTitle: (context) {
            documentTitle.appName = context.l10n.adminAppTitle(
              BrandConfig.appName,
            );
            return documentTitle.title;
          },
          localizationsDelegates:
              AppLocalizationConfig.appLocalizationsDelegates,
          supportedLocales: AppLocalizationConfig.supportedLocales,
          routerConfig: router.config(
            includePrefixMatches: true,
            navigatorObservers: router.navigatorObservers,
            deepLinkTransformer: router.knownAddress,
            deepLinkBuilder: fromAddressBar
                ? null
                : (_) => initialPath == null
                      ? DeepLink.defaultPath
                      : DeepLink.path(initialPath),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, StaffSessionState state) async {
    _states.add(state);
    await settle(tester);
  }

  Future<void> signIn(WidgetTester tester, AdminStaffRole role) {
    final staff = staffOf(role);
    // The modules read the contract, whose ids match the fake data sources.
    session.staff = staffOf(role, id: fakeStaffId(role)).toCurrentStaff();
    return emit(
      tester,
      StaffSessionState(staff: staff, status: const StateStatus.success()),
    );
  }

  /// Timed pumps: a snackbar or the splash spinner never lets
  /// `pumpAndSettle` finish.
  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> dispose() async {
    await _states.close();
    await navigation.close();
    badges.dispose();
    await sl.reset();
  }
}
