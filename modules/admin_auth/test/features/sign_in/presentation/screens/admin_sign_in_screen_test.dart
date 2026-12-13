import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:admin_auth/src/features/sign_in/presentation/screens/admin_sign_in_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/session_end_reason.dart';
import '../../../../helpers/staff_fixtures.dart';

class _MockSignInUseCase extends Mock implements SignInUseCase {}

void main() {
  late _MockSignInUseCase useCase;
  late SignInBloc bloc;

  setUpAll(() {
    registerFallbackValue(const SignInParams(email: '', password: ''));
  });

  setUp(() => useCase = _MockSignInUseCase());

  void answer(Either<Failure, StaffMember> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  // The bloc is created inside the test so its events run in the test's
  // fake-async zone.
  Future<void> pump(
    WidgetTester tester, {
    StaffSessionEndReason? sessionEndReason,
  }) async {
    bloc = SignInBloc(useCase, sessionEndReasonUseCase(sessionEndReason))
      ..add(const SignInEvent.started());
    addTearDown(bloc.close);
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminAuthLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminAuthLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: const AdminSignInScreen(),
        ),
      ),
    );
  }

  Finder input(Type field) => find.descendant(
    of: find.byType(field),
    matching: find.byType(EditableText),
  );

  Future<void> fillIn(WidgetTester tester) async {
    await tester.enterText(input(KezinTextField), ' admin@kezin.test ');
    await tester.enterText(input(KezinPasswordField), 'kezin-admin-demo');
    await _settleBloc(tester);
  }

  KezinButton button(WidgetTester tester) =>
      tester.widget<KezinButton>(find.byType(KezinButton));

  Future<void> submitWith(WidgetTester tester, Failure failure) async {
    answer(Left(failure));
    await pump(tester);
    await fillIn(tester);
    await tester.tap(find.byType(KezinButton));
    await tester.pumpAndSettle();
  }

  testWidgets('the sign-in form meets the WCAG 2.2 AA guidelines', (
    tester,
  ) async {
    await pump(tester);
    await expectMeetsWcagAa(tester);
  });

  testWidgets('each field announces its label once', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(find.bySemanticsLabel('Email'), findsOneWidget);
    expect(find.bySemanticsLabel('Password'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('after an idle end the inactivity message shows', (
    tester,
  ) async {
    await pump(tester, sessionEndReason: StaffSessionEndReason.idle);
    await _settleBloc(tester);

    expect(
      find.text('You were signed out after 30 minutes of inactivity.'),
      findsOneWidget,
    );
  });

  testWidgets('after a revoked session the session-ended message shows', (
    tester,
  ) async {
    await pump(tester, sessionEndReason: StaffSessionEndReason.revoked);
    await _settleBloc(tester);

    expect(
      find.text('Your session has ended. Sign in again.'),
      findsOneWidget,
    );
  });

  testWidgets('a first open shows no session message', (tester) async {
    await pump(tester);
    await _settleBloc(tester);

    expect(find.byType(KezinBanner), findsNothing);
  });

  testWidgets('submit is disabled until both fields are filled', (
    tester,
  ) async {
    await pump(tester);
    expect(button(tester).onPressed, isNull);

    await tester.enterText(input(KezinTextField), '   ');
    await tester.enterText(input(KezinPasswordField), 'x');
    await _settleBloc(tester);
    expect(button(tester).onPressed, isNull);

    await tester.enterText(input(KezinTextField), 'admin@kezin.test');
    await _settleBloc(tester);
    expect(button(tester).onPressed, isNotNull);
  });

  testWidgets('the form submits the e-mail and the password', (tester) async {
    answer(const Right(admin));
    await pump(tester);
    await fillIn(tester);

    await tester.tap(find.byType(KezinButton));
    await tester.pumpAndSettle();

    final params =
        verify(() => useCase(captureAny())).captured.single as SignInParams;
    expect(params.email, ' admin@kezin.test ');
    expect(params.password, 'kezin-admin-demo');
    expect(bloc.state.status.isSuccess, isTrue);
  });

  testWidgets('Enter in the password field submits', (tester) async {
    answer(const Right(admin));
    await pump(tester);
    await fillIn(tester);

    await tester.showKeyboard(input(KezinPasswordField));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    verify(() => useCase(any())).called(1);
  });

  testWidgets('wrong credentials show one message, the form stays enabled', (
    tester,
  ) async {
    await submitWith(
      tester,
      const StaffCredentialsInvalidFailure(source: 'test'),
    );

    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.byType(KezinBanner), findsOneWidget);
    expect(button(tester).onPressed, isNotNull);
  });

  testWidgets('a lockout disables the button for that e-mail only, then ends', (
    tester,
  ) async {
    final blockedUntil = DateTime.now().toUtc().add(
      const Duration(minutes: 15),
    );
    await submitWith(
      tester,
      StaffAccountLockedFailure(source: 'test', blockedUntil: blockedUntil),
    );

    final time = DateFormat.Hm('en').format(blockedUntil.toLocal());
    expect(
      find.text(
        'Too many failed attempts. Sign-in is locked until $time.',
      ),
      findsOneWidget,
    );
    expect(button(tester).onPressed, isNull);
    final email = tester
        .widget<EditableText>(find.byType(EditableText).first)
        .controller
        .text;
    await tester.enterText(find.byType(KezinTextField), 'other@kezin.test');
    await _settleBloc(tester);
    expect(find.byType(KezinBanner), findsNothing);
    expect(button(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(KezinTextField), email);
    await _settleBloc(tester);
    expect(button(tester).onPressed, isNull);

    await tester.pump(const Duration(minutes: 15, seconds: 1));
    await _settleBloc(tester);

    expect(find.byType(KezinBanner), findsNothing);
    expect(button(tester).onPressed, isNotNull);
    expect(
      tester.widget<KezinTextField>(find.byType(KezinTextField)).availability,
      KezinFieldAvailability.enabled,
    );
  });

  testWidgets('a lockout without a time keeps the form enabled', (
    tester,
  ) async {
    await submitWith(tester, const StaffAccountLockedFailure(source: 'test'));

    expect(
      find.text(
        'Too many failed attempts. Sign-in is locked for now; '
        'try again later.',
      ),
      findsOneWidget,
    );
    expect(button(tester).onPressed, isNotNull);
  });

  final messages = <String, Failure>{
    'This account is disabled. Contact an administrator.':
        const StaffAccountDisabledFailure(source: 'test'),
    'This account is suspended.': const StaffAccountSuspendedFailure(
      source: 'test',
    ),
    'Too many sign-in attempts. Wait a minute and try again.':
        const StaffSignInRateLimitedFailure(source: 'test'),
    'Could not sign in. Try again.': const AdminApiFailure(
      source: 'test',
      statusCode: 400,
      errorCode: 'SOMETHING_NEW',
    ),
  };
  for (final MapEntry(key: message, value: failure) in messages.entries) {
    testWidgets('shows "$message"', (tester) async {
      await submitWith(tester, failure);
      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('no network shows the shared no-connection text', (
    tester,
  ) async {
    await submitWith(tester, const NoConnectionFailure(source: 'test'));

    final context = tester.element(find.byType(AdminSignInScreen));
    expect(
      find.text(
        const NoConnectionFailure(source: 'test').messageTextOrDefault(context),
      ),
      findsOneWidget,
    );
  });
}

/// Lets the bloc handle the field events, then rebuilds with the new state.
Future<void> _settleBloc(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}
