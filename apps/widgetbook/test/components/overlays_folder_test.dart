import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/overlays/overlay_launcher.dart';
import 'package:kezin_widgetbook/src/components/overlays/overlays_folder.dart';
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
    await tester.pumpAndSettle();
  }

  List<WidgetbookComponent> components() => [
    ...?OverlaysFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  /// What each family shows inline, or after its launcher is tapped.
  const shown = {
    'Menu': KezinMenu,
    'Popover': KezinPopover,
    'Tooltip': KezinTooltip,
    'BottomSheet': KezinBottomSheet<bool>,
    'PermissionDialog': KezinPermissionDialog,
    'Dialog': KezinDialog<bool>,
    'Drawer': KezinDrawer<bool>,
    // The catalogue is 1600 wide: the desktop alert.
    'Alert': KezinDialog<bool>,
  };

  test('every overlay family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), OverlaysFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Menu'], [
      ...OverlaysFolder.menuVariants.keys,
      'Adaptive',
    ]);
    expect(useCases['Popover'], OverlaysFolder.popoverVariants.keys);
    expect(useCases['BottomSheet'], OverlaysFolder.bottomSheetVariants.keys);
    expect(useCases['Dialog'], OverlaysFolder.dialogVariants.keys);
    expect(useCases['Drawer'], OverlaysFolder.drawerVariants.keys);
    expect(useCases['Tooltip'], ['Tooltip']);
    expect(useCases['PermissionDialog'], ['PermissionDialog']);
    expect(useCases['Alert'], ['Adaptive']);
  });

  testWidgets('the Alert use case opens a sheet alert at mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final alert = components()
        .singleWhere((component) => component.name == 'Alert')
        .useCases
        .single;
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        localizationsDelegates:
            DesignSystemLocalizations.localizationsDelegates,
        supportedLocales: DesignSystemLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: alert.builder)),
      ),
    );
    await tester.tap(find.text(OverlaysFolder.open));
    await tester.pumpAndSettle();
    expect(find.byType(KezinBottomSheet<bool>), findsOneWidget);
    expect(find.byType(KezinDialog<bool>), findsNothing);
  });

  testWidgets('every use case renders and opens its overlay', (tester) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = [
          KezinWidgetbook.componentsFolder,
          OverlaysFolder.name,
          component.name,
          useCase.name,
        ].join('/').replaceAll(' ', '-').toLowerCase();
        await pumpCatalogue(tester, '/?path=$path');
        expect(tester.takeException(), isNull, reason: path);

        if (find.byType(OverlayLauncher).evaluate().isNotEmpty) {
          await tester.tap(find.text(OverlaysFolder.open));
          // The drawer's loading progress never settles.
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }
        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(shown[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('overlays open in the theme of the use case, not the app', (
    tester,
  ) async {
    final dark = KezinTheme.dark();
    for (final open in <void Function(BuildContext)>[
      (anchor) => KezinPopover.show<void>(
        anchor,
        builder: (_) => const Text(OverlaysFolder.text),
      ),
      (anchor) => KezinDrawer.show<void>(
        anchor,
        builder: (_) => const KezinDrawer<void>(
          title: OverlaysFolder.title,
          child: Text(OverlaysFolder.text),
        ),
      ),
      (anchor) => KezinDialog.show<void>(
        anchor,
        builder: (_) => const KezinDialog<void>(title: OverlaysFolder.title),
      ),
      (anchor) => KezinBottomSheet.show<void>(
        anchor,
        builder: (_) =>
            const KezinBottomSheet<void>(title: OverlaysFolder.title),
      ),
      (anchor) => KezinMenu.show(
        anchor,
        title: OverlaysFolder.title,
        items: OverlaysFolder.menuItems(),
      ),
      (anchor) => KezinAlert.show<void>(
        anchor,
        title: OverlaysFolder.title,
        primaryAction: const KezinOverlayAction(label: OverlaysFolder.primary),
      ),
      (anchor) => KezinPermissionDialog.show(
        anchor,
        icon: KezinIcons.camera,
        title: OverlaysFolder.title,
        description: OverlaysFolder.text,
        allowLabel: OverlaysFolder.allow,
        notNowLabel: OverlaysFolder.notNow,
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates:
              DesignSystemLocalizations.localizationsDelegates,
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          home: Theme(
            data: dark,
            child: Scaffold(
              body: OverlayLauncher(label: OverlaysFolder.open, onOpen: open),
            ),
          ),
        ),
      );
      await tester.tap(find.text(OverlaysFolder.open));
      await tester.pumpAndSettle();
      final text = find.text(OverlaysFolder.text).evaluate().isNotEmpty
          ? find.text(OverlaysFolder.text)
          : find.text(OverlaysFolder.title);
      expect(
        Theme.of(tester.element(text)).colorScheme.surface,
        dark.colorScheme.surface,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
