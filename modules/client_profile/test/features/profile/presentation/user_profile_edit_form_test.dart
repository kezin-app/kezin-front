import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/user_profile_edit_form.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

/// The former `BaseButton` call sites of the profile editor (story 13,
/// UX-DR11): Save changes, Log out and Remove account are Kezin buttons
/// that follow the form's enabled, loading and handler state.
void main() {
  usePackageAssets();

  late TextEditingController fullName;
  late TextEditingController phone;
  late List<String> calls;

  setUp(() {
    fullName = TextEditingController(text: 'Aigerim Sadykova');
    phone = TextEditingController(text: '700 123 45 67');
    calls = [];
  });

  tearDown(() {
    fullName.dispose();
    phone.dispose();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool canSave = true,
    StateStatus saveStatus = const StateStatus.initial(),
    StateStatus deletionStatus = const StateStatus.initial(),
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: dark ? KezinTheme.dark() : KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
        home: UserProfileEditForm(
          fullName: const FieldState(value: 'Aigerim Sadykova'),
          phoneNumber: const FieldState(
            value: UserPhoneNumber(
              countryCode: 'KZ',
              dialCode: '+7',
              number: '7001234567',
            ),
          ),
          saveStatus: saveStatus,
          accountDeletionStatus: deletionStatus,
          hasUnsavedChanges: false,
          canSaveChanges: canSave,
          country: KezinCountry.fallback,
          fullNameController: fullName,
          phoneNumberController: phone,
          onFullNameChanged: (_) {},
          onPhoneNumberChanged: (_) {},
          onCountryCodeTap: (_) {},
          onSavePressed: () => calls.add('save'),
          onLogoutPressed: () => calls.add('logout'),
          onRemoveAccountPressed: () => calls.add('remove'),
          onPopDiscardRequested: () async => false,
        ),
      ),
    );
    await tester.pump();
  }

  KezinButton button(WidgetTester tester, String label) =>
      tester.widget<KezinButton>(find.widgetWithText(KezinButton, label));

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    group('$theme theme', () {
      testWidgets('Save changes is off until the form can be saved', (
        tester,
      ) async {
        await pump(tester, canSave: false, dark: dark);

        expect(button(tester, 'Save changes').onPressed, isNull);
        await tester.tap(find.text('Save changes'));
        expect(calls, isEmpty);
      });

      testWidgets('Save changes calls its handler', (tester) async {
        await pump(tester, dark: dark);

        expect(button(tester, 'Save changes').onPressed, isNotNull);
        expect(button(tester, 'Save changes').loading, isFalse);
        await tester.tap(find.text('Save changes'));
        expect(calls, ['save']);
      });

      testWidgets('Save changes shows its loading state and ignores taps', (
        tester,
      ) async {
        await pump(tester, saveStatus: const StateStatus.loading(), dark: dark);

        expect(button(tester, 'Save changes').loading, isTrue);
        await tester.tap(
          find.byWidgetPredicate((w) => w is KezinButton && w.loading),
          warnIfMissed: false,
        );
        expect(calls, isEmpty);
      });

      testWidgets('Log out and Remove account call their handlers', (
        tester,
      ) async {
        await pump(tester, dark: dark);

        await tester.tap(find.text('Log out'));
        await tester.tap(find.text('Remove account'));
        expect(calls, ['logout', 'remove']);
      });

      testWidgets('Remove account shows its loading state while it runs', (
        tester,
      ) async {
        await pump(
          tester,
          deletionStatus: const StateStatus.loading(),
          dark: dark,
        );

        final remove = tester.widget<KezinButton>(
          find.byWidgetPredicate(
            (w) => w is KezinButton && w.leadingIcon == KezinIcons.trash,
          ),
        );
        expect(remove.loading, isTrue);
        expect(button(tester, 'Log out').loading, isFalse);
        expect(button(tester, 'Save changes').loading, isFalse);
      });
    });
  }
}
