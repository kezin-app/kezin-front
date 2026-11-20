import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/shell/shell_folder.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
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
    'BottomNavigation': KezinBottomNavigation,
    'MobileHeader': KezinMobileHeader,
    'Sidebar': KezinSidebar,
    'DesktopHeader': KezinDesktopHeader,
    'DesktopFooter': KezinDesktopFooter,
    'MobileFooter': KezinMobileFooter,
  };

  List<WidgetbookComponent> components() => [
    ...?ShellFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => [
    KezinWidgetbook.componentsFolder,
    ShellFolder.name,
    component,
    useCase,
  ].join('/').replaceAll(' ', '-').toLowerCase();

  test('every shell family has its Figma variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(ShellFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['BottomNavigation'], ShellFolder.bottomVariants.keys);
    expect(useCases['MobileHeader'], ShellFolder.headerVariants.keys);
    expect(useCases['Sidebar'], ShellFolder.sidebarVariants.keys);
    expect(useCases['DesktopHeader'], ShellFolder.desktopHeaderVariants.keys);
    expect(useCases['DesktopFooter'], ShellFolder.footerVariants);
    expect(useCases['MobileFooter'], ShellFolder.footerVariants);
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');
        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(families[component.name] ?? Widget),
          findsOneWidget,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: index)
        in ShellFolder.bottomVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('BottomNavigation', name)}');
      final bar = first<KezinBottomNavigation>(tester);
      expect(bar.selectedIndex, index, reason: name);
      expect(bar.createLabel, ShellFolder.createLabel, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: greeting)
        in ShellFolder.headerVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('MobileHeader', name)}');
      expect(
        first<KezinMobileHeader>(tester).greeting != null,
        greeting,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: collapsed)
        in ShellFolder.sidebarVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Sidebar', name)}');
      expect(first<KezinSidebar>(tester).collapsed, collapsed, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: guest)
        in ShellFolder.desktopHeaderVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('DesktopHeader', name)}');
      final header = first<KezinDesktopHeader>(tester);
      expect(header.signInLabel != null, guest, reason: name);
      expect(header.destinations.length, guest ? 3 : 4, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('selection and the sidebar toggle react to taps', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('BottomNavigation', 'Feed')}');
    await tester.tap(find.text('Профиль'));
    await tester.pump();
    expect(first<KezinBottomNavigation>(tester).selectedIndex, 3);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(tester, '/?path=${path('Sidebar', 'Expanded')}');
    await tester.tap(find.text('Пользователи'));
    await tester.pump();
    expect(first<KezinSidebar>(tester).selectedIndex, 1);
    await tester.tap(find.bySemanticsLabel('Collapse menu'));
    await tester.pump();
    expect(first<KezinSidebar>(tester).collapsed, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('DesktopHeader', 'Signed in')}',
    );
    await tester.tap(find.text('Уведомления'));
    await tester.pump();
    expect(first<KezinDesktopHeader>(tester).selectedIndex, 2);
    // The catalogue panels may cover the end of the stage; choose directly.
    first<KezinDesktopHeader>(tester).languages[2].onSelected();
    await tester.pump();
    expect(first<KezinDesktopHeader>(tester).languageLabel, 'EN');
    await tester.pumpWidget(const SizedBox.shrink());

    // A selection does not carry over to the guest variant.
    await pumpCatalogue(tester, '/?path=${path('DesktopHeader', 'Guest')}');
    expect(first<KezinDesktopHeader>(tester).selectedIndex, 0);
  });
}
