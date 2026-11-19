import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/inputs/inputs_folder.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(KezinWidgetbook(initialRoute: initialRoute));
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
  };

  testWidgets('every use case renders its input in a sized stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = [
          KezinWidgetbook.componentsFolder,
          InputsFolder.name,
          component.name,
          useCase.name,
        ].join('/').replaceAll(' ', '-').toLowerCase();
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
