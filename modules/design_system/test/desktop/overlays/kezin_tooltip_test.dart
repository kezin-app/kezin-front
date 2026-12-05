import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/overlays/overlay_harness.dart';
import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  group('KezinTooltip', () {
    Future<void> pump(WidgetTester tester, String message) => pumpPanel(
      tester,
      KezinTooltip(
        message: message,
        child: KezinIconButton(
          icon: KezinIcons.settings,
          semanticLabel: 'Настройки',
          onPressed: () {},
        ),
      ),
    );

    testWidgets('hover shows it after the wait; exit hides it', (
      tester,
    ) async {
      await pump(tester, 'Настройки профиля');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(KezinIconButton)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Настройки профиля'), findsNothing);
      await tester.pump(KezinMotion.tooltipWait);
      expect(find.text('Настройки профиля'), findsOneWidget);
      final bubble = tester.getRect(find.text('Настройки профиля'));
      expect(
        bubble.bottom,
        lessThan(tester.getRect(find.byType(KezinIconButton)).top),
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump(KezinMotion.durationShort);
      expect(find.text('Настройки профиля'), findsNothing);
    });

    testWidgets('long press shows it for a while; wraps at 320', (
      tester,
    ) async {
      final long = 'Очень длинная подсказка ' * 10;
      await pump(tester, long);
      await tester.longPress(find.byType(KezinIconButton));
      await tester.pump();
      expect(find.text(long), findsOneWidget);
      expect(tester.getSize(find.text(long)).width, lessThanOrEqualTo(296));
      await tester.pump(KezinMotion.tooltipDisplay);
      expect(find.text(long), findsNothing);
    });

    testWidgets('keyboard focus shows it, Escape hides it', (tester) async {
      await pump(tester, 'Настройки профиля');
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.text('Настройки профиля'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Настройки профиля'), findsNothing);
    });

    testWidgets('the trigger keeps its name; empty text shows nothing', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, '');
      await tester.longPress(find.byType(KezinIconButton));
      await tester.pump();
      expect(find.bySemanticsLabel('Настройки'), findsOneWidget);
      final inverse = KezinTheme.light().colorScheme.inverseSurface;
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == inverse,
        ),
        findsNothing,
      );
      semantics.dispose();
    });
  });
}
