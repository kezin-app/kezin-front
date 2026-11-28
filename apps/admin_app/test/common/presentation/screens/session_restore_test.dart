import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiPackageModule;
import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockSessionBloc extends Mock implements StaffSessionBloc {}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

/// The template users list never gets an answer: it stays loading, so the
/// search field is the only state on screen.
class _PendingApiClient extends Fake implements ApiClient {
  @override
  Future<ApiResponse<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    ApiOptions? options,
    ApiCancelToken? cancelToken,
    ApiProgressCallback? onReceiveProgress,
  }) => Completer<ApiResponse<T>>().future;
}

const _admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@kezin.test',
  displayName: 'Admin',
  role: StaffRole.admin,
  isEmergency: false,
);

const _moderator = StaffMember(
  userId: 'staff-moderator',
  email: 'moderator@kezin.test',
  displayName: 'Moderator',
  role: StaffRole.moderator,
  isEmergency: false,
);

const _draft = 'unsaved search draft';

void main() {
  late _MockSessionBloc sessionBloc;
  late StreamController<StaffSessionState> sessionStates;

  setUpAll(
    () => registerFallbackValue(const StaffSessionEvent.checkRequested()),
  );

  setUp(() async {
    await sl.reset();
    sl
      ..registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider())
      ..registerSingleton<ApiClient>(
        _PendingApiClient(),
        instanceName: 'protectedApiClient',
      );
    final gh = GetItHelper(sl);
    await AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
    await AdminUsersPackageModule().init(gh);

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

  // The users list stays loading, so frames are pumped for a fixed time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> emit(WidgetTester tester, StaffSessionState state) async {
    sessionStates.add(state);
    await settle(tester);
  }

  Finder searchField() => find.descendant(
    of: find.byType(KezinSearchBar),
    matching: find.byType(EditableText),
  );

  /// Signs in as [_admin], opens Users and types a search draft.
  Future<void> openUsersWithDraft(WidgetTester tester) async {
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
        ],
        child: MaterialApp.router(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates:
              AppLocalizationConfig.appLocalizationsDelegates,
          supportedLocales: AppLocalizationConfig.supportedLocales,
          routerConfig: router.config(
            includePrefixMatches: true,
            deepLinkBuilder: (_) => DeepLink.defaultPath,
          ),
        ),
      ),
    );
    await tester.pump();
    await emit(
      tester,
      const StaffSessionState(staff: _admin, status: StateStatus.success()),
    );

    await tester.tap(find.text('Users'));
    await settle(tester);
    await tester.enterText(searchField().first, _draft);
    await settle(tester);
    expect(find.text(_draft), findsOneWidget);
  }

  Future<void> endSessionAndSignIn(
    WidgetTester tester,
    StaffMember signedIn,
  ) async {
    await emit(
      tester,
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );
    // The sign-in screen covers the kept shell.
    expect(find.byType(KezinPasswordField), findsOneWidget);
    expect(find.text(_draft), findsNothing);

    await emit(
      tester,
      const StaffSessionState(
        status: StateStatus.loading(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );
    await emit(
      tester,
      StaffSessionState(staff: signedIn, status: const StateStatus.success()),
    );
    expect(find.byType(KezinPasswordField), findsNothing);
  }

  testWidgets(
    'signing in again after an idle end restores the screen and input',
    (tester) async {
      await openUsersWithDraft(tester);

      await endSessionAndSignIn(tester, _admin);

      expect(find.text(_draft), findsOneWidget);
    },
  );

  testWidgets('another staff member signing in gets a fresh shell', (
    tester,
  ) async {
    await openUsersWithDraft(tester);

    await endSessionAndSignIn(tester, _moderator);

    expect(find.text(_draft), findsNothing);
  });

  testWidgets('a sign-out drops the shell', (tester) async {
    await openUsersWithDraft(tester);

    await emit(tester, const StaffSessionState(status: StateStatus.success()));
    expect(find.byType(KezinPasswordField), findsOneWidget);
    await emit(
      tester,
      const StaffSessionState(staff: _admin, status: StateStatus.success()),
    );

    expect(find.text(_draft), findsNothing);
  });
}
