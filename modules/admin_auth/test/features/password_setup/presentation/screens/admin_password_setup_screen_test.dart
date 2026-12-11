import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/repositories/password_setup_repository.dart';
import 'package:admin_auth/src/features/password_setup/domain/usecases/set_up_password_use_case.dart';
import 'package:admin_auth/src/features/password_setup/presentation/blocs/password_setup/password_setup_bloc.dart';
import 'package:admin_auth/src/features/password_setup/presentation/screens/admin_password_setup_screen.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:admin_auth/src/features/sign_in/presentation/screens/admin_sign_in_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/session_end_reason.dart';

class _MockPasswordSetupRepository extends Mock
    implements PasswordSetupRepository {}

class _MockSignInUseCase extends Mock implements SignInUseCase {}

/// The auth routes under a root, as `apps/admin_app` mounts them.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: const EmptyShellRoute('TestRoot').page,
      path: '/',
      children: adminAuthRoutes,
    ),
  ];
}

const _token = 'kezin-setup-demo-0000000000000000000001';
const _password = 'correct horse battery';

void main() {
  late _MockPasswordSetupRepository repository;

  setUp(() {
    repository = _MockPasswordSetupRepository();
    // The real use case, so the screen shows its rules; only the
    // repository is mocked.
    final useCase = SetUpPasswordUseCase(repository);
    GetIt.instance
      ..registerFactoryParam<PasswordSetupBloc, String?, void>(
        (token, _) => PasswordSetupBloc(useCase, token),
      )
      ..registerFactory<SignInBloc>(
        () => SignInBloc(_MockSignInUseCase(), sessionEndReasonUseCase()),
      );
  });

  tearDown(() => GetIt.instance.reset());

  void answer(Either<Failure, Unit> result) => when(
    () => repository.setUpPassword(
      token: any(named: 'token'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  void verifyNothingSent() => verifyNever(
    () => repository.setUpPassword(
      token: any(named: 'token'),
      password: any(named: 'password'),
    ),
  );

  Future<void> open(WidgetTester tester, String link) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = _TestRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => CoreNavigationBloc(),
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
          routerConfig: router.config(
            deepLinkBuilder: (_) => DeepLink.path(link),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('removes the setup token from the address bar', (tester) async {
    final reported = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          final arguments = call.arguments as Map<Object?, Object?>;
          reported.add((arguments['uri'] ?? arguments['location']).toString());
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );

    await open(tester, '/sign-in/password-setup?token=$_token');

    // The last address the screen reports has no query.
    expect(reported, isNotEmpty);
    expect(reported.last, '/sign-in/password-setup');
  });

  Future<void> openWithToken(WidgetTester tester) =>
      open(tester, '/sign-in/password-setup?token=$_token');

  Finder field(int index) => find
      .descendant(
        of: find.byType(KezinPasswordField),
        matching: find.byType(EditableText),
      )
      .at(index);

  Future<void> fillIn(
    WidgetTester tester,
    String password, [
    String? confirmation,
  ]) async {
    await tester.enterText(field(0), password);
    await tester.enterText(field(1), confirmation ?? password);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.byType(KezinButton));
    await tester.pumpAndSettle();
  }

  String editableText(WidgetTester tester, int index) =>
      tester.widget<EditableText>(field(index)).controller.text;

  testWidgets('the link opens the form with two password fields', (
    tester,
  ) async {
    await openWithToken(tester);

    expect(find.byType(AdminPasswordSetupScreen), findsOneWidget);
    expect(find.byType(KezinPasswordField), findsNWidgets(2));
    expect(find.text('New password'), findsOneWidget);
    expect(find.text('Repeat the password'), findsOneWidget);
    expect(
      tester.widget<KezinButton>(find.byType(KezinButton)).onPressed,
      isNull,
    );
  });

  testWidgets('a short password shows an inline error and sends nothing', (
    tester,
  ) async {
    await openWithToken(tester);
    await fillIn(tester, 'too-short');
    await submit(tester);

    expect(find.text('Use at least 12 characters.'), findsOneWidget);
    expect(editableText(tester, 0), 'too-short');
    verifyNothingSent();
  });

  testWidgets('a password over 72 bytes shows an inline error', (
    tester,
  ) async {
    await openWithToken(tester);
    await fillIn(tester, 'ж' * 37);
    await submit(tester);

    expect(
      find.text('The password is too long. Use fewer characters.'),
      findsOneWidget,
    );
    verifyNothingSent();
  });

  testWidgets('different entries show a mismatch and send nothing', (
    tester,
  ) async {
    await openWithToken(tester);
    await fillIn(tester, _password, '$_password!');
    await submit(tester);

    expect(find.text('The passwords do not match.'), findsOneWidget);
    verifyNothingSent();
  });

  testWidgets('a weak password shows its message and clears the fields', (
    tester,
  ) async {
    answer(const Left(PasswordTooWeakFailure(source: 'test')));
    await openWithToken(tester);
    await fillIn(tester, _password);
    await submit(tester);

    expect(
      find.text('This password is too easy to guess. Choose another one.'),
      findsOneWidget,
    );
    expect(editableText(tester, 0), isEmpty);
    expect(editableText(tester, 1), isEmpty);
  });

  testWidgets('a used or expired link shows the full-screen state', (
    tester,
  ) async {
    answer(const Left(SetupTokenInvalidFailure(source: 'test')));
    await openWithToken(tester);
    await fillIn(tester, _password);
    await submit(tester);

    expect(find.byType(KezinAnswerPage), findsOneWidget);
    expect(find.text('This link no longer works'), findsOneWidget);
    expect(find.byType(KezinPasswordField), findsNothing);

    await tester.tap(find.text('Go to sign-in'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminSignInScreen), findsOneWidget);
  });

  testWidgets('a link without a token shows the full-screen state', (
    tester,
  ) async {
    await open(tester, '/sign-in/password-setup');

    expect(find.byType(KezinAnswerPage), findsOneWidget);
    // In the middle of the window, with the action under the text.
    final window = tester.getRect(find.byType(AdminPasswordSetupScreen));
    final title = tester.getRect(find.text('This link no longer works'));
    final action = tester.getRect(find.byType(KezinButton));
    expect(title.center.dx, closeTo(window.center.dx, 0.5));
    expect(action.center.dx, closeTo(window.center.dx, 0.5));
    expect(action.bottom, lessThan(window.bottom - 100));
    verifyNothingSent();
  });

  testWidgets('another failure shows the error banner', (tester) async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    await openWithToken(tester);
    await fillIn(tester, _password);
    await submit(tester);

    expect(find.byType(KezinBanner), findsOneWidget);
    expect(find.byType(AdminPasswordSetupScreen), findsOneWidget);
  });

  testWidgets('another error code shows the generic message', (tester) async {
    answer(
      const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 422,
          errorCode: 'VALIDATION_FAILED',
        ),
      ),
    );
    await openWithToken(tester);
    await fillIn(tester, _password);
    await submit(tester);

    expect(find.text('Could not set the password. Try again.'), findsOneWidget);
    expect(editableText(tester, 0), isEmpty);
  });

  testWidgets('after setup the sign-in screen opens with a confirmation', (
    tester,
  ) async {
    answer(const Right(unit));
    await openWithToken(tester);
    await fillIn(tester, _password);
    // Not pumpAndSettle: it would run the snackbar's 4 s timer out.
    await tester.tap(find.byType(KezinButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    verify(
      () => repository.setUpPassword(token: _token, password: _password),
    ).called(1);
    expect(find.byType(AdminPasswordSetupScreen), findsNothing);
    expect(find.byType(AdminSignInScreen), findsOneWidget);
    expect(
      find.text('Password set. Sign in with your email and the new password.'),
      findsOneWidget,
    );
  });
}
