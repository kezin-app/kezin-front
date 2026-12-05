import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'overlay_harness.dart';

const _title = 'Удалить встречу?';

void main() {
  usePackageAssets();

  group('actions', () {
    testWidgets('onPressed runs, then the overlay closes with the value', (
      tester,
    ) async {
      final log = <String>[];
      await pumpOverlayHost(tester, (context) async {
        final value = await KezinBottomSheet.show<int>(
          context,
          builder: (_) => KezinBottomSheet<int>(
            title: _title,
            primaryAction: KezinOverlayAction(
              label: 'Да',
              value: 7,
              onPressed: () => log.add('pressed'),
            ),
          ),
        );
        log.add('closed $value');
      });
      await openOverlay(tester);
      await tester.tap(find.text('Да'));
      await tester.pumpAndSettle();
      expect(log, ['pressed', 'closed 7']);
    });

    testWidgets('closes: false runs onPressed and stays open', (tester) async {
      var pressed = 0;
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => KezinBottomSheet<void>(
            title: _title,
            primaryAction: KezinOverlayAction(
              label: 'Проверить',
              closes: false,
              onPressed: () => pressed++,
            ),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tap(find.text('Проверить'));
      await tester.pumpAndSettle();
      expect(pressed, 1);
      expect(find.byType(KezinBottomSheet<void>), findsOneWidget);
    });

    testWidgets('loading ignores taps', (tester) async {
      var pressed = 0;
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => KezinBottomSheet<void>(
            title: _title,
            primaryAction: KezinOverlayAction(
              label: 'Проверить',
              loading: true,
              onPressed: () => pressed++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find.byType(KezinButton),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(pressed, 0);
      expect(find.byType(KezinBottomSheet<void>), findsOneWidget);
    });

    testWidgets('an action that pushes a route closes only its overlay', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinDialog.show<void>(
          context,
          builder: (dialogContext) => KezinDialog<void>(
            title: _title,
            primaryAction: KezinOverlayAction(
              label: 'Дальше',
              onPressed: () => Navigator.of(dialogContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('next page')),
                ),
              ),
            ),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      await tester.tap(find.text('Дальше'));
      await tester.pumpAndSettle();
      expect(find.text('next page'), findsOneWidget);
      expect(find.byType(KezinDialog<void>), findsNothing);
    });

    testWidgets('a panel inline inside another overlay closes nothing', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => const KezinBottomSheet<void>(
            title: 'Внешняя',
            child: KezinDialog<void>(
              title: 'Внутренняя',
              primaryAction: KezinOverlayAction(label: 'Внутри'),
            ),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tap(find.text('Внутри'));
      await tester.pumpAndSettle();
      expect(find.text('Внешняя'), findsOneWidget);
    });

    testWidgets('a second tap while closing does not close the page below', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinDialog.show<void>(
          context,
          builder: (_) => const KezinDialog<void>(
            title: _title,
            primaryAction: KezinOverlayAction(label: 'Да'),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      await tester.tap(find.text('Да'));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.text('Да'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('navigators', () {
    Future<void> pumpNested(
      WidgetTester tester,
      void Function(BuildContext) open, {
      double width = 390,
    }) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Column(
            children: [
              Expanded(
                child: Navigator(
                  key: const Key('nested'),
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: Builder(
                        builder: (context) => GestureDetector(
                          onTap: () => open(context),
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(key: Key('tab bar'), height: 80),
            ],
          ),
        ),
      );
    }

    bool onRoot(WidgetTester tester, Finder panel) => find
        .descendant(
          of: find.byKey(const Key('nested')),
          matching: panel,
        )
        .evaluate()
        .isEmpty;

    for (final root in [true, false]) {
      testWidgets('sheet with useRootNavigator $root', (tester) async {
        await pumpNested(
          tester,
          (context) => KezinBottomSheet.show<void>(
            context,
            useRootNavigator: root,
            builder: (_) => const KezinBottomSheet<void>(title: _title),
          ),
        );
        await openOverlay(tester);
        final sheet = find.byType(KezinBottomSheet<void>);
        expect(onRoot(tester, sheet), root);
        expect(tester.getRect(sheet).bottom, root ? 800 : 720);
      });
    }

    testWidgets('menu with useRootNavigator opens on the root', (
      tester,
    ) async {
      await pumpNested(
        tester,
        (context) => KezinMenu.show(
          context,
          useRootNavigator: true,
          items: [
            KezinMenuItem(
              label: 'Изменить',
              icon: KezinIcons.pencil,
              onSelected: () {},
            ),
          ],
        ),
      );
      await openOverlay(tester);
      expect(onRoot(tester, find.byType(KezinMenu)), isTrue);
    });

    testWidgets('alert sheet opens on the root by default', (tester) async {
      await pumpNested(
        tester,
        (context) => KezinAlert.show<void>(
          context,
          title: _title,
          primaryAction: const KezinOverlayAction(label: 'OK'),
        ),
      );
      await openOverlay(tester);
      expect(onRoot(tester, find.byType(KezinBottomSheet<void>)), isTrue);
    });
  });

  group('popover', () {
    testWidgets('follows its anchor when the window changes', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinPopover.show<void>(
          context,
          builder: (_) => const Text('Подробности'),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      final before = tester.getRect(find.byType(KezinPopover)).center.dx;
      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byType(KezinPopover)).center.dx;
      expect(after, closeTo(500, 2));
      expect(before, closeTo(640, 2));
    });

    testWidgets('a surface too narrow for the pointer gets none', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinPopover.show<void>(
          context,
          builder: (_) => const SizedBox(width: 10, height: 10),
          padded: false,
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      final arrows = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(CustomMultiChildLayout),
              matching: find.byType(CustomPaint),
            ),
          )
          .where((paint) => paint.painter != null);
      for (final arrow in arrows) {
        expect(
          tester.getSize(find.byWidget(arrow)),
          Size.zero,
        );
      }
    });

    testWidgets('a window smaller than its insets still lays out', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 500, bottom: 500);
      addTearDown(tester.view.resetPadding);
      await pumpOverlayHost(
        tester,
        (context) => KezinPopover.show<void>(
          context,
          builder: (_) => const Text('Подробности'),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(KezinPopover), findsOneWidget);
    });
  });

  group('split button', () {
    testWidgets('stays enabled while open, ignores a second tap, focus '
        'returns on close', (tester) async {
      var shown = 0;
      await pumpPanel(
        tester,
        SizedBox(
          width: 358,
          child: KezinSplitButton(
            label: 'Сохранить',
            menuSemanticLabel: 'Ещё',
            onPressed: () {},
            menuItems: [
              KezinMenuItem(
                label: 'Черновик',
                icon: KezinIcons.pencil,
                onSelected: () => shown++,
              ),
            ],
          ),
        ),
        width: 1280,
      );
      await tester.tap(find.byType(KezinIconButton));
      await tester.pump();
      expect(
        tester.widget<KezinIconButton>(find.byType(KezinIconButton)).onPressed,
        isNotNull,
      );
      await tester.pumpAndSettle();
      expect(find.byType(KezinMenu), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(KezinMenu), findsNothing);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find
                .ancestor(
                  of: find.byWidgetPredicate(
                    (w) =>
                        w is Focus &&
                        w.focusNode == FocusManager.instance.primaryFocus,
                  ),
                  matching: find.byType(KezinIconButton),
                )
                .evaluate()
                .isNotEmpty ||
            focused?.findAncestorWidgetOfExactType<KezinIconButton>() != null,
        isTrue,
      );
      expect(shown, 0);
    });
  });

  group('tooltip', () {
    Future<void> pump(WidgetTester tester, String message) => pumpPanel(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 120),
          KezinTooltip(
            message: message,
            child: KezinIconButton(
              icon: KezinIcons.settings,
              semanticLabel: 'Настройки',
              onPressed: () {},
            ),
          ),
          const TextField(),
        ],
      ),
    );

    testWidgets('Escape hides it while focus is elsewhere', (tester) async {
      await pump(tester, 'Подсказка');
      await tester.tap(find.byType(TextField));
      await tester.longPress(find.byType(KezinIconButton));
      await tester.pump();
      expect(find.text('Подсказка'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Подсказка'), findsNothing);
    });

    testWidgets('stays open while the pointer is over the bubble', (
      tester,
    ) async {
      await pump(tester, 'Подсказка');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(KezinIconButton)));
      await tester.pump(KezinMotion.tooltipWait);
      await tester.pump();
      expect(find.text('Подсказка'), findsOneWidget);
      await mouse.moveTo(tester.getCenter(find.text('Подсказка')));
      await tester.pump(KezinMotion.durationShort * 2);
      expect(find.text('Подсказка'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pump(KezinMotion.durationShort);
      expect(find.text('Подсказка'), findsNothing);
    });

    testWidgets('an empty message hides it', (tester) async {
      await pump(tester, 'Подсказка');
      await tester.longPress(find.byType(KezinIconButton));
      await tester.pump();
      expect(find.text('Подсказка'), findsOneWidget);
      await pump(tester, '');
      await tester.pump();
      expect(find.text('Подсказка'), findsNothing);
      await tester.pump(KezinMotion.tooltipDisplay);
    });
  });

  group('panels', () {
    testWidgets('an Alert sheet with actions honours showClose', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        const SizedBox(
          width: 440,
          child: KezinBottomSheet<void>(
            type: KezinBottomSheetType.alert,
            title: _title,
            showClose: true,
            primaryAction: KezinOverlayAction(label: 'OK'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
    });

    test('Alert or Short dialogs cannot drop the scroll view', () {
      expect(
        () => KezinDialog<void>(
          title: _title,
          type: KezinDialogType.alert,
          length: KezinDialogLength.long,
          scrollable: false,
        ),
        throwsAssertionError,
      );
      expect(
        () => KezinMenu(
          items: [
            KezinMenuItem(label: 'a', icon: KezinIcons.add, onSelected: () {}),
          ],
          selection: true,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('drawer follows the opener direction under an LTR app', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Builder(
                builder: (context) => GestureDetector(
                  onTap: () => KezinDrawer.show<void>(
                    context,
                    builder: (_) => const KezinDrawer<void>(
                      title: 'Детали',
                      scrollable: false,
                      child: SizedBox.expand(),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.getRect(find.byType(KezinDrawer<void>)).left, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
