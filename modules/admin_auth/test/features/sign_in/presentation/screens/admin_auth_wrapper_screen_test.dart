import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/session_end_reason.dart';
import '../../../../helpers/staff_fixtures.dart';

class _MockSignInUseCase extends Mock implements SignInUseCase {}

/// The module routes, mounted at the root as the app mounts them under its
/// root route.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    for (final route in adminAuthRoutes)
      AutoRoute(
        page: route.page,
        path: '/${route.path}',
        initial: true,
        children: route.children,
      ),
  ];
}

class _MockCoreNavigationBloc
    extends MockBloc<CoreNavigationEvent, CoreNavigationState>
    implements CoreNavigationBloc {}

void main() {
  late _MockSignInUseCase useCase;
  late _MockCoreNavigationBloc navigationBloc;

  setUpAll(() {
    registerFallbackValue(const SignInParams(email: '', password: ''));
    registerFallbackValue(const CoreNavigationEvent.authenticated());
  });

  setUp(() {
    useCase = _MockSignInUseCase();
    navigationBloc = _MockCoreNavigationBloc();
    when(() => navigationBloc.state).thenReturn(const CoreNavigationState());
    when(
      () => useCase(any()),
    ).thenAnswer((_) async => const Right<Failure, StaffMember>(admin));
    sl.registerFactory<SignInBloc>(
      () => SignInBloc(useCase, sessionEndReasonUseCase()),
    );
  });

  tearDown(sl.reset);

  Finder input(Type field) => find.descendant(
    of: find.byType(field),
    matching: find.byType(EditableText),
  );

  testWidgets('a successful sign-in sends authenticated once', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = _TestRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<CoreNavigationBloc>.value(
        value: navigationBloc,
        child: MaterialApp.router(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AdminAuthLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: AdminAuthLocalizations.supportedLocales,
          routerConfig: router.config(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(input(KezinTextField), 'admin@kezin.test');
    await tester.enterText(input(KezinPasswordField), 'kezin-admin-demo');
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(KezinButton));
    await tester.pumpAndSettle();

    verify(
      () => navigationBloc.add(const CoreNavigationEvent.authenticated()),
    ).called(1);
  });
}
