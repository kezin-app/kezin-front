import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiPackageModule;
import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class MockStaffSessionBloc extends Mock implements StaffSessionBloc {}

class MockCoreNavigationBloc extends Mock implements CoreNavigationBloc {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

StaffMember staffOf(StaffRole role, {String? id}) => StaffMember(
  userId: id ?? 'staff-${role.name}',
  email: '${role.name}@kezin.test',
  displayName: 'Staff ${role.name}',
  role: role,
  isEmergency: false,
);

/// The admin shell under the real router, with a mocked staff session the
/// test drives with [emit].
class ShellHarness {
  ShellHarness._();

  late final MockStaffSessionBloc sessionBloc;
  late final StreamController<StaffSessionState> _states;
  late final MockCoreNavigationBloc navigation;
  final AdminSectionBadges badges = AdminSectionBadges();
  final AdminRouteRegistry registry = AdminRouteRegistry();
  late final AdminAppRouter router;

  static Future<ShellHarness> create() async {
    registerFallbackValue(const StaffSessionEvent.checkRequested());
    registerFallbackValue(const CoreNavigationEvent.loggedOut());
    await sl.reset();
    sl.registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider());
    final gh = GetItHelper(sl);
    await AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
    await AdminModerationPackageModule().init(gh);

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
    when(() => harness.navigation.state).thenReturn(
      const CoreNavigationState(),
    );
    when(
      () => harness.navigation.stream,
    ).thenAnswer((_) => const Stream<CoreNavigationState>.empty());
    when(harness.navigation.close).thenAnswer((_) async {});
    return harness;
  }

  /// Opens the app at [initialPath] on a 1280 x 900 desktop window.
  Future<void> pump(
    WidgetTester tester, {
    String? initialPath,
    Size size = const Size(1280, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = AdminAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<StaffSessionBloc>.value(value: sessionBloc),
          BlocProvider<CoreNavigationBloc>.value(value: navigation),
          RepositoryProvider.value(value: registry),
          RepositoryProvider.value(value: badges),
        ],
        child: MaterialApp.router(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates:
              AppLocalizationConfig.appLocalizationsDelegates,
          supportedLocales: AppLocalizationConfig.supportedLocales,
          routerConfig: router.config(
            includePrefixMatches: true,
            deepLinkBuilder: (_) => initialPath == null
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

  Future<void> signIn(WidgetTester tester, StaffRole role) => emit(
    tester,
    StaffSessionState(
      staff: staffOf(role),
      status: const StateStatus.success(),
    ),
  );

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
