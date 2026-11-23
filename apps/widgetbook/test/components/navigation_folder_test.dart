import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/navigation/navigation_folder.dart';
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

  const families = {
    'Tabs': KezinTabs,
    'NavigationItem': KezinNavigationItem,
    'Breadcrumbs': KezinBreadcrumbs,
    'Stepper': KezinStepper,
    'StepIndicator': KezinStepIndicator,
    'NavigationTab': KezinNavigationTab,
    'CreateDestination': KezinCreateDestination,
  };

  List<WidgetbookComponent> components() => [
    ...?NavigationFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => [
    KezinWidgetbook.componentsFolder,
    NavigationFolder.name,
    component,
    useCase,
  ].join('/').replaceAll(' ', '-').toLowerCase();

  test('every navigation family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(NavigationFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Tabs'], hasLength(20));
    expect(useCases['NavigationItem'], NavigationFolder.itemVariants.keys);
    expect(useCases['Breadcrumbs'], ['Full', 'Collapsed']);
    expect(useCases['Stepper'], NavigationFolder.stepperVariants.keys);
    expect(useCases['StepIndicator'], ['1', '2', '3']);
    expect(useCases['NavigationTab'], ['Unselected', 'Selected']);
    expect(useCases['CreateDestination'], ['Default']);
  });

  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: look, value: (appearance, layout))
        in NavigationFolder.tabsAppearances.entries)
      for (final MapEntry(key: active, value: index)
          in NavigationFolder.activeVariants.entries)
        'Tabs/$look $active': (tester, reason) {
          final tabs = first<KezinTabs>(tester);
          expect(tabs.appearance, appearance, reason: reason);
          expect(tabs.layout, layout, reason: reason);
          expect(tabs.selectedIndex, index, reason: reason);
        },
    for (final MapEntry(key: name, value: (layout, selected))
        in NavigationFolder.itemVariants.entries)
      'NavigationItem/$name': (tester, reason) {
        final item = first<KezinNavigationItem>(tester);
        expect(item.layout, layout, reason: reason);
        expect(item.selected, selected, reason: reason);
      },
    for (final MapEntry(key: name, value: layout)
        in NavigationFolder.breadcrumbsVariants.entries)
      'Breadcrumbs/$name': (tester, reason) => expect(
        first<KezinBreadcrumbs>(tester).layout,
        layout,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: (orientation, current, error))
        in NavigationFolder.stepperVariants.entries)
      'Stepper/$name': (tester, reason) {
        final stepper = first<KezinStepper>(tester);
        expect(stepper.orientation, orientation, reason: reason);
        expect(stepper.currentIndex, current, reason: reason);
        expect(stepper.hasError, error, reason: reason);
      },
    for (final MapEntry(key: name, value: current)
        in NavigationFolder.indicatorVariants.entries)
      'StepIndicator/$name': (tester, reason) => expect(
        first<KezinStepIndicator>(tester).currentIndex,
        current,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: selected)
        in NavigationFolder.navigationTabVariants.entries)
      'NavigationTab/$name': (tester, reason) => expect(
        first<KezinNavigationTab>(tester).selected,
        selected,
        reason: reason,
      ),
    'CreateDestination/Default': (tester, reason) => expect(
      first<KezinCreateDestination>(tester).label,
      NavigationFolder.createLabel,
      reason: reason,
    ),
  };

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');

        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: route,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          KezinSize.referenceWidthMobile,
          reason: route,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, route);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('tabs and navigation items react to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('Tabs', 'Primary Fixed First')}',
    );
    await tester.tap(find.text(NavigationFolder.tabLabels[1]));
    await tester.pump();
    expect(first<KezinTabs>(tester).selectedIndex, 1);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('NavigationItem', 'Vertical Unselected')}',
    );
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<KezinNavigationItem>(tester).selected, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('NavigationTab', 'Unselected')}',
    );
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<KezinNavigationTab>(tester).selected, isTrue);
  });

  testWidgets('navigation tab shows the badge and can be disabled', (
    tester,
  ) async {
    final route = path('NavigationTab', 'Selected');
    await pumpCatalogue(tester, '/?path=$route&knobs={Show%20Badge:true}');
    expect(first<KezinNavigationTab>(tester).badge, isNotNull);
    expect(
      find.descendant(
        of: find.byType(KezinNavigationTab),
        matching: find.byType(KezinBadge),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(tester, '/?path=$route&knobs={Enabled:false}');
    expect(first<KezinNavigationTab>(tester).badge, isNull);
    expect(first<KezinNavigationTab>(tester).onPressed, isNull);
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<KezinNavigationTab>(tester).selected, isTrue);
  });

  testWidgets('create destination falls back to the default label', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('CreateDestination', 'Default')}&knobs={Label:}',
    );
    expect(tester.takeException(), isNull);
    expect(
      first<KezinCreateDestination>(tester).label,
      NavigationFolder.createLabel,
    );
  });
}
