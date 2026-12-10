import 'package:admin_auth/admin_auth.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_auth/features/password_setup/data/datasources/fake_password_setup_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_auth.dart';

/// First-time password setup on the real blocs and the seeded fake server
/// (BRQ-13 4.3, R11; Story 201.3): the screen in every interface language,
/// its blocking state and the loading state of the one submit button.
void main() {
  const operation = FakePasswordSetupRemoteDataSource.setUpPasswordOp;
  const password = 'correct-horse-battery';
  final setup =
      '/sign-in/password-setup'
      '?token=${FakePasswordSetupRemoteDataSource.demoTokens.first}';

  late AdminFakeEnvironment environment;
  late MockCoreNavigationBloc navigation;

  setUp(() async {
    environment = await AdminFakeEnvironment.create();
    navigation = mockNavigation();
  });
  tearDown(() => environment.dispose());

  Finder inputs() => find.descendant(
    of: find.byType(KezinPasswordField),
    matching: find.byType(EditableText),
  );

  Finder submit() => find.byType(KezinButton);

  Finder errorBanner() => find.byWidgetPredicate(
    (widget) => widget is KezinBanner && widget.tone == KezinBannerTone.error,
  );

  Future<void> fillIn(WidgetTester tester, {String? confirmation}) async {
    await tester.enterText(inputs().first, password);
    await tester.enterText(inputs().last, confirmation ?? password);
    await tester.pump();
  }

  for (final locale in authLocales) {
    testWidgets('$locale: a valid link opens two password fields and one '
        'button (Story 201.3)', (tester) async {
      await pumpAuth(
        tester,
        path: setup,
        navigation: navigation,
        locale: locale,
      );
      final l10n = lookupAdminAuthLocalizations(locale);

      expect(find.text(l10n.passwordSetupTitle), findsOneWidget);
      expect(find.byType(KezinPasswordField), findsNWidgets(2));
      expect(
        find.widgetWithText(KezinButton, l10n.passwordSetupSubmit),
        findsOneWidget,
      );
      expect(tester.widget<KezinButton>(submit()).onPressed, isNull);
      expect(find.byType(KezinAnswerPage), findsNothing);
    });

    testWidgets('$locale: a link without a token is the full-screen '
        'invalid-link state and sends nothing (Story 201.3)', (tester) async {
      await pumpAuth(
        tester,
        path: '/sign-in/password-setup',
        navigation: navigation,
        locale: locale,
      );
      final l10n = lookupAdminAuthLocalizations(locale);

      expect(find.byType(KezinAnswerPage), findsOneWidget);
      expect(find.text(l10n.passwordSetupLinkInvalidTitle), findsOneWidget);
      expect(find.byType(KezinPasswordField), findsNothing);
      expect(FakeCallControl.instance.calls(operation), 0);
    });

    testWidgets('$locale: different entries show the mismatch under the '
        'confirmation and send nothing (Story 201.3)', (tester) async {
      await pumpAuth(
        tester,
        path: setup,
        navigation: navigation,
        locale: locale,
      );
      await fillIn(tester, confirmation: '$password-other');
      await tester.tap(submit());
      await settleAdmin(tester);

      expect(
        find.text(
          lookupAdminAuthLocalizations(locale).passwordSetupErrorMismatch,
        ),
        findsOneWidget,
      );
      expect(FakeCallControl.instance.calls(operation), 0);
    });
  }

  testWidgets('setting the password loads on the submit button only, then '
      'sign-in opens with a snackbar', (tester) async {
    await pumpAuth(tester, path: setup, navigation: navigation);
    await fillIn(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: submit(),
      operation: operation,
    );

    final l10n = lookupAdminAuthLocalizations(const Locale('en'));
    // The sign-in form took the place of the setup form.
    expect(find.byType(KezinTextField), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(l10n.passwordSetupSuccess), findsOneWidget);
  });

  testWidgets('a failed request loads on the submit button only, then the '
      'button is back and the failure shows in a banner', (tester) async {
    await pumpAuth(tester, path: setup, navigation: navigation);
    await fillIn(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: submit(),
      operation: operation,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );

    expect(errorBanner(), findsOneWidget);
    expect(find.byType(KezinAnswerPage), findsNothing);
  });

  testWidgets('a used link turns the screen into the invalid-link state', (
    tester,
  ) async {
    await pumpAuth(tester, path: setup, navigation: navigation);
    await fillIn(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: submit(),
      operation: operation,
      failWith: (statusCode: 410, errorCode: 'SETUP_TOKEN_INVALID'),
    );

    expect(find.byType(KezinAnswerPage), findsOneWidget);
    expect(find.byType(KezinPasswordField), findsNothing);
  });
}
