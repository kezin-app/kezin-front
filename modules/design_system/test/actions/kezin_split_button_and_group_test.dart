import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  group('KezinSplitButton', () {
    testWidgets('main part fills the row, 4 dp gap, 48 dp menu button', (
      tester,
    ) async {
      var main = 0;
      var menu = 0;
      await pumpAction(
        tester,
        SizedBox(
          width: 358,
          child: KezinSplitButton(
            label: 'Сохранить',
            menuSemanticLabel: 'Ещё действия',
            onPressed: () => main++,
            onMenuPressed: () => menu++,
          ),
        ),
      );
      final primary = tester.getRect(find.byType(KezinButton));
      final menuButton = tester.getRect(
        find.descendant(
          of: find.byType(KezinIconButton),
          matching: actionFrame,
        ),
      );
      expect(primary.width, 358 - 4 - 48);
      expect(menuButton.size, const Size.square(48));
      expect(menuButton.left - primary.right, 4);

      await tester.tap(find.byType(KezinButton));
      await tester.tap(find.byType(KezinIconButton));
      expect((main, menu), (1, 1));
    });

    testWidgets('menuOpen is the expanded state of the menu button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: noop,
          onMenuPressed: noop,
          menuOpen: true,
        ),
        layout: (child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      );
      expect(
        tester.getSemantics(find.byType(KezinIconButton)),
        isSemantics(
          label: 'Ещё действия',
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('loading keeps the main part size and ignores taps', (
      tester,
    ) async {
      var main = 0;
      Future<void> pump({required bool loading}) => pumpAction(
        tester,
        KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: () => main++,
          onMenuPressed: noop,
          loading: loading,
        ),
        layout: (child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      );
      await pump(loading: false);
      final idle = tester.getRect(find.byType(KezinButton));
      await pump(loading: true);
      expect(tester.getRect(find.byType(KezinButton)), idle);
      await tester.tap(find.byType(KezinButton));
      expect(main, 0);
    });
    testWidgets('loading disables the menu part too', (tester) async {
      var menu = 0;
      await pumpAction(
        tester,
        KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: noop,
          onMenuPressed: () => menu++,
          loading: true,
        ),
        layout: (child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      );
      expect(
        tester.widget<KezinIconButton>(find.byType(KezinIconButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byType(KezinIconButton));
      expect(menu, 0);
    });

    test('both callbacks are null or neither is', () {
      expect(
        () => KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: noop,
          onMenuPressed: null,
        ),
        throwsAssertionError,
      );
      expect(
        () => KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: null,
          onMenuPressed: noop,
        ),
        throwsAssertionError,
      );
      expect(
        () => const KezinSplitButton(
          label: 'Сохранить',
          menuSemanticLabel: 'Ещё действия',
          onPressed: null,
          onMenuPressed: null,
        ),
        returnsNormally,
      );
    });
  });

  group('KezinButtonGroup', () {
    List<Widget> buttons() => [
      for (final label in ['Назад', 'Отмена', 'Далее'])
        KezinButton(
          label: label,
          onPressed: noop,
          type: KezinButtonType.outlined,
        ),
    ];

    testWidgets('horizontal: equal widths with 8 dp gaps at 358', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(width: 358, child: KezinButtonGroup(children: buttons())),
      );
      final rects = [
        for (final element in tester.elementList(find.byType(KezinButton)))
          tester.getRect(find.byWidget(element.widget)),
      ];
      const width = (358 - 2 * 8) / 3;
      for (final rect in rects) {
        expect(rect.width, closeTo(width, 0.01));
        expect(rect.height, 48);
      }
      expect(rects[1].left - rects[0].right, closeTo(8, 0.01));
      expect(rects[2].left - rects[1].right, closeTo(8, 0.01));
    });

    testWidgets('vertical: stacked full width with 8 dp gaps', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(
          width: 358,
          child: KezinButtonGroup(
            orientation: KezinButtonGroupOrientation.vertical,
            children: buttons(),
          ),
        ),
      );
      final rects = [
        for (final element in tester.elementList(find.byType(KezinButton)))
          tester.getRect(find.byWidget(element.widget)),
      ];
      for (final rect in rects) {
        expect(rect.width, 358);
      }
      expect(rects[1].top - rects[0].bottom, 8);
      expect(rects[2].top - rects[1].bottom, 8);
    });
  });
}
