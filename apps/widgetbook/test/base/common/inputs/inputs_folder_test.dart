import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/inputs/inputs_folder.dart';
import 'package:kezin_widgetbook/src/base/common/inputs/selection_field_use_cases.dart';
import 'package:kezin_widgetbook/src/base/common/inputs/slider_use_cases.dart';
import 'package:kezin_widgetbook/src/catalogue_tree.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      KezinWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// The family components with the widget type each use case shows.
  const families = {
    'TextField': KezinTextField,
    'PhoneField': KezinPhoneField,
    'PasswordField': KezinPasswordField,
    'NumberField': KezinNumberField,
    'TextArea': KezinTextArea,
    'OTP/Input': KezinOtpInput,
    'OTP/Resend': KezinOtpResend,
    'FormField': KezinFormField,
    'FormGroup': KezinFormGroup,
    'CountryList': KezinCountryList,
    'SelectField': KezinSelectField<String>,
    'Combobox': KezinCombobox<String>,
    'MultiSelect': KezinMultiSelect<String>,
    'DateField': KezinDateField,
    'DateRangeField': KezinDateRangeField,
    'TimeField': KezinTimeField,
    'Slider': KezinSlider,
    'RangeSlider': KezinRangeSlider,
    'RangeField': KezinRangeField,
  };

  List<WidgetbookComponent> components() => [
    ...?InputsFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every input family has its Figma variants as use cases', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(InputsFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['TextField'], [
      'Filled Medium',
      'Filled Compact',
      'Outlined Medium',
      'Outlined Compact',
    ]);
    expect(useCases['OTP/Input'], ['Length 4', 'Length 6']);
    expect(useCases['OTP/Resend'], ['Cooldown', 'Ready', 'Sending', 'Error']);
    for (final family in SelectionFieldUseCases.families) {
      final masked = const {
        'DateField',
        'DateRangeField',
        'TimeField',
      }.contains(family);
      expect(
        useCases[family],
        masked
            ? SelectionFieldUseCases.maskedVariants.keys
            : SelectionFieldUseCases.variants.keys,
      );
    }
    expect(useCases['Slider'], SliderUseCases.sliderVariants.keys);
    expect(useCases['RangeSlider'], SliderUseCases.sliderVariants.keys);
    expect(useCases['RangeField'], SliderUseCases.fieldVariants.keys);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: (appearance, size))
        in InputsFolder.textFieldVariants.entries)
      'TextField/$name': (tester, reason) {
        final field = first<KezinTextField>(tester);
        expect(field.appearance, appearance, reason: reason);
        expect(field.size, size, reason: reason);
      },
    for (final length in [4, 6])
      'OTP/Input/Length $length': (tester, reason) =>
          expect(first<KezinOtpInput>(tester).length, length, reason: reason),
    for (final status in KezinOtpResendStatus.values)
      'OTP/Resend/${status.name[0].toUpperCase()}${status.name.substring(1)}':
          (tester, reason) => expect(
            first<KezinOtpResend>(tester).status,
            status,
            reason: reason,
          ),
    for (final MapEntry(key: name, value: (mode, filled))
        in SelectionFieldUseCases.variants.entries) ...{
      'SelectField/$name': (tester, reason) {
        final field = first<KezinSelectField<String>>(tester);
        expect(field.inputMode, mode, reason: reason);
        expect(field.value != null, filled, reason: reason);
      },
      'MultiSelect/$name': (tester, reason) {
        final field = first<KezinMultiSelect<String>>(tester);
        expect(field.inputMode, mode, reason: reason);
        expect(field.values.isNotEmpty, filled, reason: reason);
      },
      'Combobox/$name': (tester, reason) {
        final field = first<KezinCombobox<String>>(tester);
        expect(field.inputMode, mode, reason: reason);
        expect(field.value != null, filled, reason: reason);
      },
    },
    for (final MapEntry(key: name, value: filled)
        in SelectionFieldUseCases.maskedVariants.entries) ...{
      'DateField/$name': (tester, reason) => expect(
        first<KezinDateField>(tester).value != null,
        filled,
        reason: reason,
      ),
      'DateRangeField/$name': (tester, reason) => expect(
        first<KezinDateRangeField>(tester).value != null,
        filled,
        reason: reason,
      ),
      'TimeField/$name': (tester, reason) => expect(
        first<KezinTimeField>(tester).value != null,
        filled,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: divisions)
        in SliderUseCases.sliderVariants.entries) ...{
      'Slider/$name': (tester, reason) => expect(
        first<KezinSlider>(tester).divisions,
        divisions,
        reason: reason,
      ),
      'RangeSlider/$name': (tester, reason) => expect(
        first<KezinRangeSlider>(tester).divisions,
        divisions,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: (initial, min, max))
        in SliderUseCases.fieldVariants.entries)
      'RangeField/$name': (tester, reason) {
        final field = first<KezinRangeField>(tester);
        expect(field.value, initial, reason: reason);
        expect((field.min, field.max), (min, max), reason: reason);
      },
  };

  testWidgets('the RangeField Error use case shows the order error', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('RangeField', 'Error')}',
    );
    final l10n = DesignSystemLocalizations.of(
      tester.element(find.byType(KezinRangeField)),
    );
    expect(find.text(l10n.rangeFieldOrder), findsOneWidget);
  });

  testWidgets('a selection field opens its list over the catalogue', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('SelectField', 'Picker Filled')}',
    );
    await tester.tap(find.text('Походы'));
    await tester.pumpAndSettle();
    expect(find.byType(KezinPopover), findsOneWidget);
    await tester.tap(find.text('Бег'));
    await tester.pumpAndSettle();
    expect(find.byType(KezinPopover), findsNothing);
    expect(find.text('Бег'), findsOneWidget);
  });

  testWidgets('the Combobox use case filters and can show "no results"', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('Combobox', 'Editable Empty')}',
    );
    final input = find.descendant(
      of: find.byType(KezinCombobox<String>),
      matching: find.byType(EditableText),
    );
    await tester.tap(input);
    await tester.pumpAndSettle();
    await tester.enterText(input, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Ничего не найдено'), findsOneWidget);
    await tester.enterText(input, 'бе');
    await tester.pumpAndSettle();
    expect(find.text('Бег'), findsOneWidget);
    expect(find.text('Кино'), findsNothing);
  });

  testWidgets('every use case renders its input in a sized stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = CatalogueTree.route(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$path');

        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          KezinSize.referenceWidthMobile,
          reason: path,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, path);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
