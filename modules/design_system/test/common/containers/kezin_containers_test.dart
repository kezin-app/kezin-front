import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

const _title = 'Заголовок';
const _body = 'Краткое описание содержимого. Текст переносится по ширине.';

Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

Widget _rtl(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: _stretched(child),
);

final _cardNode = find.descendant(
  of: find.byType(KezinCard),
  matching: find.byType(MergeSemantics),
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).kezinColors;

/// The outer surface decoration of the only container or card.
ShapeDecoration _surface(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration)
    .whereType<ShapeDecoration>()
    .firstWhere((decoration) => decoration.color != null);

/// Whether the surface of [type] draws the focus ring.
bool _hasFocusRing(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .any(
      (box) =>
          box.position == DecorationPosition.foreground &&
          box.decoration is ShapeDecoration &&
          (box.decoration as ShapeDecoration).color == null,
    );

/// The side of the foreground stroke drawn over the content of [type].
BorderSide? _foregroundSide(WidgetTester tester, Type type) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .where((box) => box.position == DecorationPosition.foreground)
    .map((box) => box.decoration)
    .whereType<ShapeDecoration>()
    .map((decoration) => (decoration.shape as RoundedRectangleBorder).side)
    .where((side) => side != BorderSide.none)
    .firstOrNull;

void main() {
  group('KezinContainer', () {
    for (final appearance in KezinContainerAppearance.values) {
      testWidgets('${appearance.name}: Corner/Large surface per Figma', (
        tester,
      ) async {
        await pumpAction(
          tester,
          KezinContainer(
            appearance: appearance,
            title: _title,
            body: const Text(_body),
          ),
          layout: _stretched,
        );
        final scheme = _scheme(tester);
        final surface = _surface(tester, KezinContainer);
        final shape = surface.shape as RoundedRectangleBorder;
        expect(shape.borderRadius, KezinShape.radiusLarge);
        switch (appearance) {
          case KezinContainerAppearance.filled:
            expect(surface.color, scheme.surfaceContainerLow);
            expect(shape.side, BorderSide.none);
            expect(surface.shadows, isEmpty);
          case KezinContainerAppearance.outlined:
            expect(surface.color, scheme.surface);
            // The stroke is painted above the content, never under it.
            final stroke = _foregroundSide(tester, KezinContainer);
            expect(stroke?.color, scheme.outlineVariant);
            expect(stroke?.width, 1);
          case KezinContainerAppearance.elevated:
            expect(surface.color, scheme.surface);
            expect(
              surface.shadows,
              tester
                  .element(find.byType(KezinContainer))
                  .kezinElevations
                  .level1,
            );
        }
      });
    }

    testWidgets('padding 16, gap 12, fills the width, hugs the height', (
      tester,
    ) async {
      var tapped = 0;
      await pumpAction(
        tester,
        KezinContainer(
          title: _title,
          body: const Text(_body),
          actionLabel: 'Подробнее',
          onAction: () => tapped++,
        ),
        layout: _stretched,
      );
      final box = tester.getRect(find.byType(KezinContainer));
      final title = tester.getRect(find.text(_title));
      final body = tester.getRect(find.text(_body));
      final action = tester.getRect(find.byType(KezinButton));
      expect(box.width, 440);
      expect(title.top - box.top, 16);
      expect(title.left - box.left, 16);
      expect(body.top - title.bottom, 12);
      expect(action.top - body.bottom, 12);
      expect(box.bottom - action.bottom, 16);
      expect(action.left - box.left, 16);
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton)).type,
        KezinButtonType.text,
      );
      final titleStyle = tester.widget<Text>(find.text(_title)).style;
      expect(titleStyle?.fontSize, KezinTypeScale.titleMedium.fontSize);
      await tester.tap(find.byType(KezinButton));
      expect(tapped, 1);
    });

    testWidgets('title and action are optional', (tester) async {
      await pumpAction(
        tester,
        const KezinContainer(body: Text(_body)),
        layout: _stretched,
      );
      expect(find.text(_title), findsNothing);
      expect(find.byType(KezinButton), findsNothing);
      final box = tester.getRect(find.byType(KezinContainer));
      expect(tester.getRect(find.text(_body)).top - box.top, 16);
    });

    testWidgets('has no hover or focus of its own', (tester) async {
      await pumpAction(
        tester,
        const KezinContainer(title: _title, body: Text(_body)),
        layout: _stretched,
      );
      expect(
        find.descendant(
          of: find.byType(KezinContainer),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
    });
  });

  group('KezinCard', () {
    testWidgets('one tap target that fires once', (tester) async {
      var tapped = 0;
      await pumpAction(
        tester,
        KezinCard(
          title: _title,
          body: const Text(_body),
          onTap: () => tapped++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text(_body));
      expect(tapped, 1);
      expect(
        find.descendant(
          of: find.byType(KezinCard),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
    });

    testWidgets('hovered and pressed swap the fill', (tester) async {
      await pumpAction(
        tester,
        KezinCard(title: _title, body: const Text(_body), onTap: () {}),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(_surface(tester, KezinCard).color, scheme.surfaceContainerLow);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(KezinCard)));
      await tester.pump();
      expect(_surface(tester, KezinCard).color, scheme.surfaceContainerHigh);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(KezinCard)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(_surface(tester, KezinCard).color, scheme.surfaceContainerHighest);
      await press.up();
      await tester.pump();
    });

    testWidgets('keyboard focus draws the ring', (tester) async {
      await pumpAction(
        tester,
        KezinCard(title: _title, onTap: () {}),
        layout: _stretched,
      );
      expect(_hasFocusRing(tester, KezinCard), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocusRing(tester, KezinCard), isTrue);
    });

    testWidgets('disabled: 0.38 opacity, no tap, not focusable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinCard(title: _title, onTap: null),
        layout: _stretched,
      );
      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        KezinState.disabledContent,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocusRing(tester, KezinCard), isFalse);
      expect(
        tester.getSemantics(_cardNode),
        matchesSemantics(
          label: _title,
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('announced as one button with its texts', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinCard(
          title: _title,
          body: const Text(_body),
          semanticLabel: 'Встреча',
          onTap: () {},
        ),
        layout: _stretched,
      );
      final node = tester.getSemantics(_cardNode);
      expect(node.label, contains('Встреча'));
      expect(node.label, contains(_title));
      expect(node.label, contains(_body));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isHeader, isFalse);
      handle.dispose();
    });

    testWidgets('Enter and Space activate the focused card', (tester) async {
      var tapped = 0;
      await pumpAction(
        tester,
        KezinCard(title: _title, onTap: () => tapped++),
        layout: _stretched,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(tapped, 2);
    });

    testWidgets('a Compact card in a horizontal list is 240 wide', (
      tester,
    ) async {
      await pumpAction(
        tester,
        SizedBox(
          height: 200,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              KezinCard(
                size: KezinCardSize.compact,
                title: _title,
                onTap: () {},
              ),
            ],
          ),
        ),
        layout: _stretched,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(KezinCard)).width,
        KezinSize.containerMinWidth,
      );
    });

    testWidgets('Regular keeps 240 minimum, Compact has none', (tester) async {
      Widget inBox(KezinCardSize size) => Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 150,
          child: KezinCard(size: size, title: _title, onTap: () {}),
        ),
      );
      await pumpAction(
        tester,
        const SizedBox.shrink(),
        layout: (_) => inBox(KezinCardSize.compact),
      );
      final compact = tester.widget<ConstrainedBox>(
        find
            .descendant(
              of: find.byType(KezinCard),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(compact.constraints.minWidth, 0);
      await pumpAction(
        tester,
        const SizedBox.shrink(),
        layout: (_) => inBox(KezinCardSize.regular),
      );
      final regular = tester.widget<ConstrainedBox>(
        find
            .descendant(
              of: find.byType(KezinCard),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(regular.constraints.minWidth, KezinSize.containerMinWidth);
    });
  });

  group('KezinDivider', () {
    Rect line(WidgetTester tester) => tester.getRect(
      find.descendant(
        of: find.byType(KezinDivider),
        matching: find.byType(ColoredBox),
      ),
    );

    for (final (inset, ltr, rtl) in [
      (KezinDividerInset.none, (0.0, 440.0), (0.0, 440.0)),
      (KezinDividerInset.start, (16.0, 440.0), (0.0, 424.0)),
      (KezinDividerInset.both, (16.0, 424.0), (16.0, 424.0)),
    ]) {
      testWidgets('${inset.name}: 1 dp, inset on the leading side', (
        tester,
      ) async {
        await pumpAction(
          tester,
          KezinDivider(inset: inset),
          layout: _stretched,
        );
        expect(line(tester).height, 1);
        expect((line(tester).left, line(tester).right), ltr);
        expect(
          tester
              .widget<ColoredBox>(
                find.descendant(
                  of: find.byType(KezinDivider),
                  matching: find.byType(ColoredBox),
                ),
              )
              .color,
          _scheme(tester).outlineVariant,
        );

        await pumpAction(tester, KezinDivider(inset: inset), layout: _rtl);
        expect((line(tester).left, line(tester).right), rtl);
      });
    }

    testWidgets('hidden from semantics; 64 in an unbounded width', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const Row(mainAxisSize: MainAxisSize.min, children: [KezinDivider()]),
      );
      expect(tester.getSize(find.byType(KezinDivider)).width, 64);
      expect(
        find.descendant(
          of: find.byType(KezinDivider),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  testWidgets('divider and container size inside intrinsic layouts', (
    tester,
  ) async {
    await pumpAction(
      tester,
      const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: KezinDivider()),
            Expanded(child: KezinContainer(body: Text(_body))),
          ],
        ),
      ),
      layout: _stretched,
    );
    expect(tester.takeException(), isNull);
    await pumpAction(
      tester,
      const IntrinsicWidth(child: KezinDivider(inset: KezinDividerInset.both)),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(KezinDivider)).height, 1);
  });

  testWidgets('callout and container in a Row take 240', (tester) async {
    await pumpAction(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KezinCallout(title: _title),
            KezinContainer(title: _title),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(KezinCallout)).width,
      KezinSize.containerMinWidth,
    );
    expect(
      tester.getSize(find.byType(KezinContainer)).width,
      KezinSize.containerMinWidth,
    );
  });

  group('KezinCallout', () {
    const overline = 'АЛМАТЫ · ВСТРЕЧАЕМСЯ ВЖИВУЮ';
    const title = 'Твои люди. Твои планы.';
    const description = 'Походы, настолки и кофе с новыми людьми.';

    KezinCallout callout(KezinCalloutSize size, KezinCalloutAppearance look) =>
        KezinCallout(
          size: size,
          appearance: look,
          overline: overline,
          title: title,
          description: description,
          primaryActionLabel: 'Найти встречу',
          onPrimaryAction: () {},
          secondaryActionLabel: 'Создать',
          onSecondaryAction: () {},
        );

    for (final size in KezinCalloutSize.values) {
      for (final look in KezinCalloutAppearance.values) {
        testWidgets('${size.name} ${look.name} per Figma', (tester) async {
          await pumpAction(
            tester,
            callout(size, look),
            width: size == KezinCalloutSize.compact ? 440 : 1440,
            layout: _stretched,
          );
          final scheme = _scheme(tester);
          final compact = size == KezinCalloutSize.compact;
          final padding = compact ? 16.0 : 32.0;
          final box = tester.getRect(find.byType(KezinCallout));
          final decoration =
              tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(KezinCallout),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as ShapeDecoration;
          expect(
            decoration.color,
            look == KezinCalloutAppearance.filled
                ? scheme.surfaceContainer
                : scheme.surface,
          );
          expect(
            (decoration.shape as RoundedRectangleBorder).borderRadius,
            KezinShape.radiusLarge,
          );
          expect(tester.getRect(find.text(overline)).top - box.top, padding);
          expect(tester.getRect(find.text(overline)).left - box.left, padding);
          expect(
            tester.getRect(find.text(title)).top -
                tester.getRect(find.text(overline)).bottom,
            8,
          );
          expect(
            tester.widget<Text>(find.text(title)).style?.fontSize,
            compact
                ? KezinTypeScale.headlineSmall.fontSize
                : KezinTypeScale.displaySmall.fontSize,
          );
          final buttons = find.byType(KezinButton);
          final primary = tester.getRect(buttons.first);
          final secondary = tester.getRect(buttons.last);
          expect(
            primary.top - tester.getRect(find.text(description)).bottom,
            compact ? 12 : 16,
          );
          if (compact) {
            expect(primary.width, box.width - 2 * padding);
            expect(secondary.top - primary.bottom, 8);
          } else {
            expect(primary.width, lessThan(box.width - 2 * padding));
            expect(secondary.left - primary.right, 8);
            expect(secondary.top, primary.top);
          }
          expect(box.bottom - secondary.bottom, padding);
        });
      }
    }

    testWidgets('optional parts are left out', (tester) async {
      await pumpAction(
        tester,
        const KezinCallout(title: title),
        layout: _stretched,
      );
      expect(find.text(overline), findsNothing);
      expect(find.byType(KezinButton), findsNothing);
      final box = tester.getRect(find.byType(KezinCallout));
      expect(box.height, tester.getSize(find.text(title)).height + 32);
    });
  });

  group('layout', () {
    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width wide with text scale 2', (
        tester,
      ) async {
        await pumpAction(
          tester,
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                KezinContainer(
                  title: longLabel,
                  body: const Text(longLabel),
                  actionLabel: longLabel,
                  onAction: () {},
                ),
                KezinCard(
                  title: longLabel,
                  body: const Text(longLabel),
                  onTap: () {},
                ),
                const KezinDivider(inset: KezinDividerInset.both),
                for (final size in KezinCalloutSize.values)
                  KezinCallout(
                    size: size,
                    overline: longLabel,
                    title: longLabel,
                    description: longLabel,
                    primaryActionLabel: longLabel,
                    onPrimaryAction: () {},
                    secondaryActionLabel: longLabel,
                    onSecondaryAction: () {},
                  ),
              ],
            ),
          ),
          width: width,
          textScale: 2,
          layout: (child) => child,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('KezinSectionHeader', () {
    testWidgets('shows title, description and a tappable action', (
      tester,
    ) async {
      var taps = 0;
      await pumpAction(
        tester,
        KezinSectionHeader(
          title: 'Сегодня',
          description: 'По вашим интересам: бег',
          actionLabel: 'Все',
          onAction: () => taps++,
        ),
        width: 440,
        layout: _stretched,
      );
      expect(find.text('Сегодня'), findsOneWidget);
      expect(find.text('По вашим интересам: бег'), findsOneWidget);
      await tester.tap(find.text('Все'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(KezinButton)).height,
        greaterThanOrEqualTo(KezinSize.buttonSmall),
      );
    });

    testWidgets('hides the description and the action when absent', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const KezinSectionHeader(title: 'Позже'),
        width: 440,
        layout: _stretched,
      );
      expect(find.byType(KezinButton), findsNothing);
      expect(find.byType(Text), findsOneWidget);
    });
  });
}
