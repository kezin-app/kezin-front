import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiPackageModule;
import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSessionBloc extends Mock implements StaffSessionBloc {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

const _token = 'kezin-setup-demo-0000000000000000000001';

void main() {
  late _MockSessionBloc sessionBloc;
  late StreamController<StaffSessionState> sessionStates;

  setUpAll(
    () => registerFallbackValue(const StaffSessionEvent.checkRequested()),
  );

  setUp(() async {
    await sl.reset();
    // The auth screens take their blocs from DI; nothing is submitted here.
    sl.registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider());
    final gh = GetItHelper(sl);
    await AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
    // The shell keeps the unread alert count of the sidebar badge.
    await AdminModerationPackageModule().init(gh);
    await AdminUsersPackageModule().init(gh);
    await registerAdminAuthFakes(sl);
    await registerAdminModerationFakes(sl);
    await registerAdminUsersFakes(sl);

    sessionStates = StreamController<StaffSessionState>.broadcast();
    sessionBloc = _MockSessionBloc();
    var state = const StaffSessionState();
    when(() => sessionBloc.state).thenAnswer((_) => state);
    when(() => sessionBloc.stream).thenAnswer((_) => sessionStates.stream);
    when(sessionBloc.close).thenAnswer((_) async {});
    sessionStates.stream.listen((next) => state = next);
  });

  tearDown(() async {
    await sessionStates.close();
    await sl.reset();
  });

  /// The app opened at [link], before the session check answers.
  Future<void> pumpAt(WidgetTester tester, String link) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = AdminAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<StaffSessionBloc>.value(value: sessionBloc),
          BlocProvider(create: (_) => CoreNavigationBloc()),
          RepositoryProvider(
            create: (_) => AdminPathOpener(router.openInShell),
          ),
          RepositoryProvider(create: (_) => AdminSectionBadges()),
        ],
        child: MaterialApp.router(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates:
              AppLocalizationConfig.appLocalizationsDelegates,
          supportedLocales: AppLocalizationConfig.supportedLocales,
          routerConfig: router.config(
            includePrefixMatches: true,
            deepLinkBuilder: (_) => DeepLink.path(link),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> open(WidgetTester tester, String link) async {
    await pumpAt(tester, link);
    // The session check finds nobody signed in.
    sessionStates.add(const StaffSessionState(status: StateStatus.success()));
    await tester.pumpAndSettle();
  }

  testWidgets('starts one session check', (tester) async {
    await open(tester, '/');

    verify(
      () => sessionBloc.add(const StaffSessionEvent.checkRequested()),
    ).called(1);
  });

  testWidgets('shows the state the session already has', (tester) async {
    sessionStates.add(const StaffSessionState(status: StateStatus.success()));
    await tester.pump();

    await pumpAt(tester, '/sign-in/password-setup?token=$_token');
    await tester.pumpAndSettle();

    expect(find.text('Set your password'), findsOneWidget);
  });

  testWidgets('the setup link opens password setup, not sign-in', (
    tester,
  ) async {
    await open(tester, '/sign-in/password-setup?token=$_token');

    expect(find.text('Set your password'), findsOneWidget);
    expect(find.byType(KezinPasswordField), findsNWidgets(2));
  });

  testWidgets('without a deep link a signed-out admin sees sign-in', (
    tester,
  ) async {
    await open(tester, '/');

    expect(find.text('Set your password'), findsNothing);
    expect(find.byType(KezinPasswordField), findsOneWidget);
  });

  testWidgets('the deep link is dropped after a sign-in and sign-out', (
    tester,
  ) async {
    await open(tester, '/sign-in/password-setup?token=$_token');

    sessionStates.add(
      const StaffSessionState(staff: _admin, status: StateStatus.success()),
    );
    await tester.pumpAndSettle();
    sessionStates.add(const StaffSessionState(status: StateStatus.success()));
    await tester.pumpAndSettle();

    expect(find.text('Set your password'), findsNothing);
    expect(find.byType(KezinPasswordField), findsOneWidget);
  });

  testWidgets('the deep link is dropped after a session re-check', (
    tester,
  ) async {
    await open(tester, '/sign-in/password-setup?token=$_token');
    expect(find.text('Set your password'), findsOneWidget);

    sessionStates.add(const StaffSessionState(status: StateStatus.loading()));
    // The splash spinner never settles.
    await tester.pump(const Duration(milliseconds: 500));
    sessionStates.add(const StaffSessionState(status: StateStatus.success()));
    await tester.pumpAndSettle();

    expect(find.text('Set your password'), findsNothing);
    expect(find.byType(KezinPasswordField), findsOneWidget);
  });

  testWidgets('a failed session check shows the failure page and retries', (
    tester,
  ) async {
    await open(tester, '/');
    clearInteractions(sessionBloc);

    sessionStates.add(
      const StaffSessionState(
        status: StateStatus.error(NoConnectionFailure(source: 'test')),
      ),
    );
    // The splash spinner under the failure page never settles.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(KezinAnswerPage), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    verify(
      () => sessionBloc.add(const StaffSessionEvent.checkRequested()),
    ).called(1);
  });
}

const _admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@kezin.test',
  displayName: 'Admin',
  role: AdminStaffRole.admin,
  isEmergency: false,
);
