import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_folder.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_value_host.dart';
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
    'Checkbox': KezinCheckbox,
    'Radio': KezinRadio<int?>,
    'Switch': KezinSwitch,
    'Chip/Filter': KezinFilterChip,
    'Chip/Choice': KezinChoiceChip,
    'Chip/Assist': KezinAssistChip,
    'Chip/Input': KezinInputChip,
    'SegmentedControl': KezinSegmentedControl,
    'FilterGroup': KezinFilterGroup,
  };

  List<WidgetbookComponent> components() => [
    ...?SelectionFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every selection family of the component catalog has use cases', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(SelectionFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Checkbox'], ['Unchecked', 'Checked', 'Indeterminate']);
    expect(useCases['Radio'], ['Unselected', 'Selected']);
    expect(useCases['Switch'], ['Off', 'On']);
    expect(useCases['Chip/Filter'], ['Unselected', 'Selected']);
    expect(useCases['Chip/Choice'], ['Unselected', 'Selected']);
    expect(useCases['Chip/Assist'], ['Enabled', 'Disabled']);
    expect(useCases['Chip/Input'], ['Enabled', 'Disabled']);
    expect(useCases['SegmentedControl'], [
      'First',
      'Second',
      'Third',
      'Fourth',
      'Fifth',
    ]);
    expect(useCases['FilterGroup'], ['Default']);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: selection)
        in SelectionFolder.checkboxVariants.entries)
      'Checkbox/$name': (tester, reason) => expect(
        first<KezinCheckbox>(tester).selection,
        selection,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: selected)
        in SelectionFolder.selectionVariants.entries) ...{
      'Radio/$name': (tester, reason) => expect(
        first<KezinRadioGroup<int?>>(tester).groupValue == 0,
        selected,
        reason: reason,
      ),
      'Chip/Filter/$name': (tester, reason) => expect(
        first<KezinFilterChip>(tester).selected,
        selected,
        reason: reason,
      ),
      'Chip/Choice/$name': (tester, reason) => expect(
        first<KezinChoiceChip>(tester).selected,
        selected,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: on)
        in SelectionFolder.switchVariants.entries)
      'Switch/$name': (tester, reason) =>
          expect(first<KezinSwitch>(tester).selected, on, reason: reason),
    for (final MapEntry(key: name, value: enabled)
        in SelectionFolder.availabilityVariants.entries) ...{
      'Chip/Assist/$name': (tester, reason) => expect(
        first<KezinAssistChip>(tester).enabled,
        enabled,
        reason: reason,
      ),
      'Chip/Input/$name': (tester, reason) => expect(
        first<KezinInputChip>(tester).enabled,
        enabled,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: active)
        in SelectionFolder.segmentedVariants.entries)
      'SegmentedControl/$name': (tester, reason) {
        final control = first<KezinSegmentedControl>(tester);
        expect(control.selectedIndex, active, reason: reason);
        expect(control.segments.length, greaterThan(active), reason: reason);
      },
  };

  testWidgets('every use case renders its selection component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = [
          KezinWidgetbook.componentsFolder,
          SelectionFolder.name,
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

  testWidgets('a use case reacts to taps and follows a new variant', (
    tester,
  ) async {
    Widget host(bool initial) => MaterialApp(
      theme: KezinTheme.light(),
      home: Material(
        child: SelectionValueHost<bool>(
          initialValue: initial,
          builder: (context, value, onChanged) => KezinSwitch(
            selected: value,
            semanticLabel: 'Switch',
            onChanged: onChanged,
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(false));
    await tester.tap(find.byType(KezinSwitch));
    await tester.pump();
    expect(tester.widget<KezinSwitch>(find.byType(KezinSwitch)).selected, true);
    await tester.pumpWidget(host(true));
    await tester.pumpWidget(host(false));
    expect(
      tester.widget<KezinSwitch>(find.byType(KezinSwitch)).selected,
      false,
    );
  });
}
