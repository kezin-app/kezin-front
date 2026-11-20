import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';
import '../../support/product_harness.dart';
import 'filter_samples.dart';

const _apply = 'Показать 12 встреч';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

KezinMobileFilterPanel _mobile({
  List<String>? log,
  bool canReset = true,
  bool canApply = true,
  String? subtitle = '5 групп · прокрутите список',
}) => KezinMobileFilterPanel(
  title: 'Фильтры',
  subtitle: subtitle,
  content: eventFilters(log: log),
  resetLabel: 'Сбросить',
  onReset: canReset ? () => log?.add('reset') : null,
  applyLabel: _apply,
  onApply: canApply ? () => log?.add('apply') : null,
  onClose: () => log?.add('close'),
);

KezinDesktopFilterPanel _desktop({
  List<String>? log,
  String status = 'all',
  bool canReset = true,
}) => KezinDesktopFilterPanel(
  title: 'Фильтры',
  subtitle: '1 группа',
  content: statusFilter(log: log, selected: status),
  resetLabel: 'Сбросить',
  onReset: canReset ? () => log?.add('reset') : null,
  applyLabel: 'Применить',
  onApply: () => log?.add('apply'),
  onClose: () => log?.add('close'),
);

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;

  group('KezinMobileFilterPanel', () {
    testWidgets('header, content, stacked Reset over Apply; callbacks', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(tester, bounded(_mobile(log: log)));
      expect(find.text('Фильтры'), findsOneWidget);
      expect(find.text('5 групп · прокрутите список'), findsOneWidget);
      final reset = tester.getRect(
        find.widgetWithText(KezinButton, 'Сбросить'),
      );
      final apply = tester.getRect(find.widgetWithText(KezinButton, _apply));
      expect(apply.top, reset.bottom + KezinSpacing.spacing8);
      expect(reset.width, 408);
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Сбросить'))
            .type,
        KezinButtonType.outlined,
      );
      // Actions stay at the bottom of the bounded panel; content scrolls.
      expect(apply.bottom, closeTo(16 + 720, 1));
      // Outer (idle) and body scroll views.
      expect(find.byType(SingleChildScrollView), findsNWidgets(2));
      await tester.tap(find.text('Сбросить'));
      await tester.tap(find.text(_apply));
      await tester.tap(find.bySemanticsLabel('Закрыть'));
      expect(log, ['reset', 'apply', 'close']);
    });

    testWidgets('without callbacks Reset and Apply are disabled; empty '
        'subtitle hides', (tester) async {
      await pumpProduct(
        tester,
        bounded(_mobile(canReset: false, canApply: false, subtitle: '')),
      );
      for (final label in ['Сбросить', _apply]) {
        expect(
          tester
              .widget<KezinButton>(find.widgetWithText(KezinButton, label))
              .onPressed,
          isNull,
        );
      }
      expect(find.text('5 групп · прокрутите список'), findsNothing);
      expect(
        () => KezinMobileFilterPanel(
          title: _runtime(''),
          content: const SizedBox(),
          resetLabel: 'Сбросить',
          onReset: null,
          applyLabel: _apply,
          onApply: null,
          onClose: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('inside an expanded, not scrollable KezinBottomSheet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(440, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: SharedLocalizations.supportedLocales,
          locale: const Locale('ru'),
          home: Builder(
            builder: (context) => Center(
              child: KezinButton(
                label: 'Фильтры',
                expand: false,
                onPressed: () => KezinBottomSheet.show<void>(
                  context,
                  builder: (_) => KezinBottomSheet<void>(
                    size: KezinBottomSheetSize.expanded,
                    scrollable: false,
                    showClose: false,
                    child: _mobile(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Фильтры'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final apply = tester.getRect(find.widgetWithText(KezinButton, _apply));
      expect(apply.bottom, lessThan(800));
      expect(apply.bottom, greaterThan(700));
      expect(apply.width, 440 - 32);
    });

    testWidgets('semantics: title header, Close named', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpProduct(tester, bounded(_mobile()));
      expect(
        tester.getSemantics(find.text('Фильтры')),
        isSemantics(isHeader: true, label: 'Фильтры'),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Закрыть')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('RTL: Close at the start-left; unbounded height hugs', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        bounded(_mobile()),
        direction: TextDirection.rtl,
      );
      final box = tester.getRect(find.byType(KezinMobileFilterPanel));
      expect(
        tester.getRect(find.byType(KezinIconButton)).left,
        closeTo(box.left, 1),
      );
      await pumpProduct(tester, _mobile());
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text(_apply), findsOneWidget);
    });

    testWidgets('short bound at text scale 2: everything scrolls', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        bounded(_mobile(), height: 240),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(find.byType(KezinMobileFilterPanel));
      expect(box.height, 240);
      // The footer is below the bound: reach it by scrolling the panel.
      final apply = find.widgetWithText(KezinButton, _apply);
      expect(tester.getRect(apply).top, greaterThan(box.bottom));
      await tester.drag(find.text('Фильтры'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(apply).bottom, lessThanOrEqualTo(box.bottom + 1));
      expect(tester.getRect(find.text('Фильтры')).bottom, lessThan(box.top));
    });

    productGoldens('mobile_filter_panel', () => bounded(_mobile()));
  });

  group('KezinDesktopFilterPanel', () {
    testWidgets('Surface, Corner/Large, padding 24; actions side by side', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(tester, bounded(_desktop(log: log)), width: 520);
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(KezinDesktopFilterPanel),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, scheme.surface);
      expect(material.shape, KezinShape.shapeLarge);
      final reset = tester.getRect(
        find.widgetWithText(KezinButton, 'Сбросить'),
      );
      final apply = tester.getRect(
        find.widgetWithText(KezinButton, 'Применить'),
      );
      expect(apply.left, reset.right + KezinSpacing.spacing12);
      expect(reset.width, apply.width);
      expect(reset.left, 16 + 24);
      await tester.tap(find.text('Заблокированные'));
      await tester.tap(find.text('Сбросить'));
      await tester.tap(find.text('Применить'));
      await tester.tap(find.bySemanticsLabel('Закрыть'));
      expect(log, ['status blocked', 'reset', 'apply', 'close']);
    });

    testWidgets('a null onReset disables Reset', (tester) async {
      final log = <String>[];
      await pumpProduct(
        tester,
        bounded(_desktop(log: log, canReset: false)),
        width: 520,
      );
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Сбросить'))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Сбросить'), warnIfMissed: false);
      expect(log, isEmpty);
    });

    testWidgets('unbounded width 520; 320 × 2 does not overflow', (
      tester,
    ) async {
      await pumpProduct(tester, bounded(_desktop()), width: null);
      expect(tester.getSize(find.byType(KezinDesktopFilterPanel)).width, 520);
      await pumpProduct(tester, bounded(_desktop()), width: 320, textScale: 2);
      expect(tester.takeException(), isNull);
    });

    productGoldens(
      'desktop_filter_panel',
      () => bounded(_desktop(status: 'blocked'), height: 480),
      width: 520,
    );
  });

  group('KezinAdminUserFilterContent', () {
    testWidgets('status as choice chips: one selected, announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await pumpProduct(tester, statusFilter(log: log, selected: 'active'));
      final chips = tester
          .widgetList<KezinChoiceChip>(find.byType(KezinChoiceChip))
          .toList();
      expect(chips.map((chip) => chip.label), [
        'Все статусы',
        'Активные',
        'Заблокированные',
      ]);
      expect(chips.where((chip) => chip.selected), hasLength(1));
      expect(
        tester.getSemantics(find.text('Активные')),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
      var group = tester.getSemantics(find.text('Активные')).parent;
      while (group != null && group.label != 'Статус участника') {
        group = group.parent;
      }
      expect(group, isNotNull, reason: 'chips announced as the status group');
      await tester.tap(find.text('Все статусы'));
      // The selected status reports nothing again.
      await tester.tap(find.text('Активные'));
      expect(log, ['status all']);
      for (final forbidden in ['Пол', 'Возраст']) {
        expect(find.text(forbidden), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('unknown status asserts', (tester) async {
      await pumpProduct(
        tester,
        bounded(statusFilter(selected: 'deleted'), height: 100),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });
}
