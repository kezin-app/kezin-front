import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'overlay_harness.dart';

void main() {
  usePackageAssets();

  List<KezinMenuItem> items(
    List<String> log, {
    bool selection = false,
  }) => [
    KezinMenuItem(
      label: 'Спорт',
      icon: KezinIcons.pencil,
      selected: selection,
      onSelected: () => log.add('Спорт'),
    ),
    KezinMenuItem(
      label: 'Скрыто',
      icon: KezinIcons.visibilityOff,
      enabled: false,
      onSelected: () => log.add('Скрыто'),
    ),
    KezinMenuItem(
      label: 'Удалить',
      icon: KezinIcons.trash,
      destructive: true,
      separated: true,
      onSelected: () => log.add('Удалить'),
    ),
  ];

  Color? textColor(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  group('KezinMenu', () {
    testWidgets('Actions: title, rows 48, divider, destructive in Error, '
        'disabled row ignores taps', (tester) async {
      final log = <String>[];
      await pumpPanel(
        tester,
        KezinMenu(items: items(log), title: 'Действия'),
      );
      final scheme = KezinTheme.light().colorScheme;
      expect(find.text('Действия'), findsOneWidget);
      expect(find.byType(KezinListItem), findsNWidgets(2));
      expect(find.byType(KezinDivider), findsOneWidget);
      expect(textColor(tester, 'Удалить'), scheme.error);
      expect(textColor(tester, 'Спорт'), scheme.onSurfaceVariant);
      expect(tester.getSize(find.byType(KezinMenu)).width, greaterThan(255));
      expect(
        tester.getSize(find.byType(KezinListItem).first).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('Скрыто'));
      await tester.tap(find.text('Удалить'));
      await tester.tap(find.text('Спорт'));
      expect(log, ['Удалить', 'Спорт']);
    });

    testWidgets('Selection: the selected row is Primary with a check', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        KezinMenu(
          items: items([], selection: true),
          type: KezinMenuType.selection,
        ),
      );
      final scheme = KezinTheme.light().colorScheme;
      expect(textColor(tester, 'Спорт'), scheme.primary);
      expect(
        find.descendant(
          of: find.byType(KezinListItem).first,
          matching: find.byWidgetPredicate(
            (w) => w is KezinIcon && w.icon == KezinIcons.check,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Sheet: Settings rows, check in a selection', (tester) async {
      await pumpPanel(
        tester,
        SizedBox(
          width: 440,
          child: KezinMenu(
            items: items([], selection: true),
            type: KezinMenuType.sheet,
            selection: true,
          ),
        ),
      );
      expect(find.byType(KezinSettingsRow), findsNWidgets(3));
      expect(
        tester.getSize(find.byType(KezinSettingsRow).first).height,
        greaterThanOrEqualTo(56),
      );
      expect(
        tester
            .widget<KezinSettingsRow>(find.byType(KezinSettingsRow).first)
            .accessory,
        KezinSettingsAccessory.check,
      );
    });

    testWidgets('arrow keys move between rows', (tester) async {
      await pumpPanel(
        tester,
        KezinMenu(
          items: [
            for (final label in ['Один', 'Два'])
              KezinMenuItem(
                label: label,
                icon: KezinIcons.pencil,
                onSelected: () {},
              ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      bool focusedIn(String label) {
        final context = FocusManager.instance.primaryFocus?.context;
        if (context == null) return false;
        var found = false;
        context.visitAncestorElements((element) {
          final widget = element.widget;
          if (widget is KezinListItem && widget.label == label) found = true;
          return !found;
        });
        return found;
      }

      expect(focusedIn('Один'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focusedIn('Два'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focusedIn('Один'), isTrue);
    });

    for (final (width, popover) in [(390.0, false), (1280.0, true)]) {
      testWidgets('show at $width opens a '
          '${popover ? 'popover' : 'bottom sheet'}; a row closes, then runs', (
        tester,
      ) async {
        final log = <String>[];
        await pumpOverlayHost(
          tester,
          (context) => KezinMenu.show(
            context,
            title: 'Действия',
            items: items(log),
          ),
          width: width,
        );
        await openOverlay(tester);
        expect(
          find.byType(KezinPopover),
          popover ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(KezinBottomSheet<void>),
          popover ? findsNothing : findsOneWidget,
        );
        expect(
          find.byType(KezinSettingsRow),
          popover ? findsNothing : findsNWidgets(3),
        );
        await tester.tap(find.text('Удалить'));
        await tester.pumpAndSettle();
        expect(log, ['Удалить']);
        expect(find.byType(KezinMenu), findsNothing);
      });
    }
  });

  group('KezinPopover', () {
    Future<void> open(
      WidgetTester tester, {
      KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
      Alignment at = Alignment.center,
      TextDirection textDirection = TextDirection.ltr,
      String? title,
    }) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinPopover.show<void>(
          context,
          title: title,
          placement: placement,
          builder: (_) => const Text('Подробности встречи'),
        ),
        width: 1280,
        anchorAlignment: at,
        textDirection: textDirection,
      );
      await openOverlay(tester);
    }

    Rect anchor(WidgetTester tester) => tester.getRect(
      find
          .ancestor(of: find.text('open'), matching: find.byType(Padding))
          .first,
    );
    Rect surface(WidgetTester tester) =>
        tester.getRect(find.byType(KezinPopover));

    testWidgets('Bottom opens under the anchor, past the 8 dp pointer', (
      tester,
    ) async {
      await open(tester);
      expect(surface(tester).top, anchor(tester).bottom + 4 + 8);
      expect(surface(tester).center.dx, closeTo(anchor(tester).center.dx, 1));
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('Bottom flips above when there is no room below', (
      tester,
    ) async {
      await open(tester, at: Alignment.bottomCenter);
      expect(surface(tester).bottom, anchor(tester).top - 4 - 8);
    });

    testWidgets('Top flips below near the top edge', (tester) async {
      await open(
        tester,
        placement: KezinPopoverPlacement.top,
        at: Alignment.topCenter,
      );
      expect(surface(tester).top, greaterThan(anchor(tester).bottom));
    });

    testWidgets('End opens on the right in LTR and the left in RTL', (
      tester,
    ) async {
      await open(tester, placement: KezinPopoverPlacement.end);
      expect(surface(tester).left, greaterThan(anchor(tester).right));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await open(
        tester,
        placement: KezinPopoverPlacement.end,
        textDirection: TextDirection.rtl,
      );
      expect(surface(tester).right, lessThan(anchor(tester).left));
    });

    testWidgets('clamped inside the window near an edge', (tester) async {
      await open(tester, at: Alignment.centerLeft);
      expect(surface(tester).left, greaterThanOrEqualTo(8));
    });

    testWidgets('header close and Escape close it; surface per Figma', (
      tester,
    ) async {
      await open(tester, title: 'Подробности');
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(KezinPopover),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(
        decoration.color,
        KezinTheme.light().colorScheme.surfaceContainerLow,
      );
      expect(decoration.shadows, isNotEmpty);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinPopover), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(KezinPopover), findsNothing);
    });
  });
}
