import 'package:admin_auth/admin_auth.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNavigationBloc extends Mock implements CoreNavigationBloc {}

/// The interface languages every auth screen is pumped in.
const authLocales = [Locale('en'), Locale('ru'), Locale('kk')];

/// The navigation bloc the app provides above the auth routes; the sign-in
/// screen tells it that the staff member is authenticated.
MockCoreNavigationBloc mockNavigation() {
  registerFallbackValue(const CoreNavigationEvent.authenticated());
  final navigation = MockCoreNavigationBloc();
  when(() => navigation.state).thenReturn(const CoreNavigationState());
  when(
    () => navigation.stream,
  ).thenAnswer((_) => const Stream<CoreNavigationState>.empty());
  when(navigation.close).thenAnswer((_) async {});
  return navigation;
}

/// Pumps the real auth routes (real blocs on the seeded fakes of an
/// `AdminFakeEnvironment`) at [path], beside the shell, in [locale].
Future<AdminTestRouter> pumpAuth(
  WidgetTester tester, {
  required String path,
  required CoreNavigationBloc navigation,
  Locale locale = const Locale('en'),
}) async {
  final router = await pumpAdminRoutes(
    tester,
    routes: adminAuthRoutes,
    mountedAt: '/',
    path: path,
    locale: locale,
    size: const Size(1280, 900),
    wrap: (app) =>
        BlocProvider<CoreNavigationBloc>.value(value: navigation, child: app),
  );
  await settleAdmin(tester);
  return router;
}
