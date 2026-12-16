import 'package:admin_auth/admin_auth.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_auth/features/sign_in/data/datasources/fake_sign_in_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_auth.dart';

/// Sign-in on the real blocs and the seeded fake server (BRQ-13 4.3, R11,
/// A16; Story 201.2): the screen in every interface language and the
/// loading state of the one button that starts the request.
void main() {
  const signIn = '/sign-in';
  const operation = FakeSignInRemoteDataSource.signInOp;

  late AdminFakeEnvironment environment;
  late MockCoreNavigationBloc navigation;

  setUp(() async {
    environment = await AdminFakeEnvironment.create();
    navigation = mockNavigation();
  });
  tearDown(() => environment.dispose());

  Finder input(Type field) => find.descendant(
    of: find.byType(field),
    matching: find.byType(EditableText),
  );

  Finder submit() => find.byType(KezinButton);

  Finder errorBanner() => find.byWidgetPredicate(
    (widget) => widget is KezinBanner && widget.tone == KezinBannerTone.error,
  );

  Future<void> fillIn(
    WidgetTester tester, {
    String email = 'admin@example.test',
    String password = FakeSignInRemoteDataSource.password,
  }) async {
    await tester.enterText(input(KezinTextField), email);
    await tester.enterText(input(KezinPasswordField), password);
    await tester.pump();
  }

  for (final locale in authLocales) {
    testWidgets('$locale: the form is two fields and one button, no MFA step '
        '(BRQ-13 R11)', (tester) async {
      await pumpAuth(
        tester,
        path: signIn,
        navigation: navigation,
        locale: locale,
      );
      final l10n = lookupAdminAuthLocalizations(locale);

      expect(find.text(l10n.authTitle), findsWidgets);
      expect(find.byType(KezinTextField), findsOneWidget);
      expect(find.byType(KezinPasswordField), findsOneWidget);
      expect(find.byType(KezinOtpInput), findsNothing);
      expect(find.widgetWithText(KezinButton, l10n.authSubmit), findsOneWidget);
      expect(submit(), findsOneWidget);
      expect(tester.widget<KezinButton>(submit()).onPressed, isNull);
      expect(errorBanner(), findsNothing);
    });

    testWidgets('$locale: wrong credentials show one message above the '
        'fields and the form stays usable (Story 201.2)', (tester) async {
      await pumpAuth(
        tester,
        path: signIn,
        navigation: navigation,
        locale: locale,
      );
      await fillIn(tester, password: 'not-the-password');
      await tester.tap(submit());
      await settleAdmin(tester);

      expect(errorBanner(), findsOneWidget);
      expect(
        tester.widget<KezinBanner>(errorBanner()).title,
        lookupAdminAuthLocalizations(locale).authErrorCredentialsInvalid,
      );
      expect(tester.widget<KezinButton>(submit()).onPressed, isNotNull);
      expect(tester.widget<KezinButton>(submit()).loading, isFalse);
      verifyNever(() => navigation.add(any()));
    });
  }

  testWidgets('a successful sign-in loads on the Sign in button only and '
      'reports the staff member once', (tester) async {
    await pumpAuth(tester, path: signIn, navigation: navigation);
    await fillIn(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: submit(),
      operation: operation,
    );

    verify(
      () => navigation.add(const CoreNavigationEvent.authenticated()),
    ).called(1);
  });

  testWidgets('a failed sign-in loads on the Sign in button only, then the '
      'button is back and the failure shows above the fields', (tester) async {
    await pumpAuth(tester, path: signIn, navigation: navigation);
    await fillIn(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: submit(),
      operation: operation,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );

    expect(errorBanner(), findsOneWidget);
    expect(tester.widget<KezinButton>(submit()).onPressed, isNotNull);
    verifyNever(() => navigation.add(any()));
  });

  testWidgets('an empty field keeps submit disabled and sends nothing '
      '(Story 201.2)', (tester) async {
    await pumpAuth(tester, path: signIn, navigation: navigation);
    await fillIn(tester, email: '   ');

    expect(tester.widget<KezinButton>(submit()).onPressed, isNull);
    await tester.tap(submit(), warnIfMissed: false);
    await settleAdmin(tester);
    expect(FakeCallControl.instance.calls(operation), 0);
  });
}
