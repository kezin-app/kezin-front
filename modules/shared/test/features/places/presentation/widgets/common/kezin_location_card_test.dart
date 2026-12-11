import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/places/presentation/widgets/common/internal/kezin_location_card_divider.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _title = 'Парк Первого Президента';
const _hours = 'Открыто круглосуточно · по данным на 12.11';

KezinLocationCard _card({
  bool selected = false,
  bool picker = true,
  ImageProvider? cover,
  VoidCallback? onTap,
}) => KezinLocationCard(
  title: _title,
  kindLabel: 'Природа · парк',
  activityLabel: '8 ближайших встреч',
  cover: cover,
  coverAlt: 'Аллея парка',
  address: picker ? 'Бостандыкский · пр. Аль-Фараби' : null,
  hours: picker ? _hours : null,
  description: picker ? 'Аллеи, фонтаны и вид на горы.' : null,
  selected: selected,
  onTap: onTap,
);

ShapeBorder _stroke(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(KezinLocationCard),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as ShapeDecoration)
        .shape;

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final card = find.byType(KezinLocationCard);

  testWidgets('none: 1 dp Outline Variant, media 112, no Save', (tester) async {
    await pumpProduct(tester, _card(), width: 320);
    final side = (_stroke(tester) as RoundedRectangleBorder).side;
    expect(side.color, theme.colorScheme.outlineVariant);
    expect(side.width, 1);
    expect(
      tester.getSize(find.byType(KezinCoverArt)).height,
      KezinSize.locationCardMedia,
    );
    expect(find.byType(KezinToggleIconButton), findsNothing);
    expect(find.text('Выбрано'), findsNothing);
    final title = tester.widget<Text>(find.text(_title));
    expect(title.maxLines, 1);
    expect(
      tester.widget<Text>(find.text('8 ближайших встреч')).style?.color,
      theme.extension<KezinBrandColors>()?.brand,
    );
    expect(find.text(_hours), findsOneWidget);
  });

  testWidgets('selected: 2 dp Primary and the «Выбрано» mark, announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _card(selected: true, onTap: () {}), width: 320);
    final side = (_stroke(tester) as RoundedRectangleBorder).side;
    expect(side.color, theme.colorScheme.primary);
    expect(side.width, 2);
    expect(find.text('Выбрано'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp(_title)).first),
      isSemantics(isButton: true, isSelected: true),
    );
    handle.dispose();
  });

  testWidgets('tile hides address, hours and description', (tester) async {
    await pumpProduct(tester, _card(picker: false), width: 320);
    expect(find.byType(KezinIcon), findsOneWidget);
    expect(find.text(_hours), findsNothing);
  });

  testWidgets('a dashed divider sits above the footer', (tester) async {
    await pumpProduct(tester, _card(picker: false), width: 320);
    expect(find.byType(KezinLocationCardDivider), findsOneWidget);
    expect(find.byType(KezinDivider), findsNothing);
  });

  testWidgets('no activity label: no footer, unless selected', (tester) async {
    await pumpProduct(tester, const KezinLocationCard(title: _title));
    expect(find.byType(KezinLocationCardDivider), findsNothing);
    expect(find.byType(KezinIcon), findsNothing);
    await pumpProduct(
      tester,
      const KezinLocationCard(title: _title, selected: true),
    );
    expect(find.byType(KezinLocationCardDivider), findsOneWidget);
    expect(find.text('Выбрано'), findsOneWidget);
  });

  testWidgets('one button: tap and Enter; null onTap is static', (
    tester,
  ) async {
    var taps = 0;
    await pumpProduct(tester, _card(onTap: () => taps++), width: 320);
    await tester.tap(find.text(_title));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 2);
    await pumpProduct(tester, _card(), width: 320);
    expect(find.byType(KezinPressable), findsNothing);
  });

  testWidgets('unbounded width 320; photo and broken photo', (tester) async {
    await pumpProduct(tester, _card(cover: testPhoto), width: null);
    expect(tester.getSize(card).width, 320);
    expect(find.byType(KezinCoverArt), findsNothing);
    await pumpProduct(tester, _card(cover: brokenPhoto), width: 320);
    expect(find.byType(KezinCoverArt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320 × 2 with long texts does not overflow', (tester) async {
    await pumpProduct(
      tester,
      _card(selected: true, onTap: () {}),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a selectable card announces not selected', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _card(onTap: () {}), width: 320);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp(_title)).first),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: false),
    );
    handle.dispose();
  });

  test('an empty activity label asserts', () {
    expect(
      () => KezinLocationCard(title: _title, activityLabel: _runtimeEmpty()),
      throwsAssertionError,
    );
  });

  testWidgets('the kind pill sits at the bottom-start of the media', (
    tester,
  ) async {
    await pumpProduct(tester, _card(picker: false), width: 320);
    final box = tester.getRect(find.byType(KezinLocationCard));
    final kind = tester.getRect(find.text('Природа · парк'));
    // Figma `Top row` is bottom-aligned: the pill ends 8 above the media end.
    expect(
      kind.center.dy,
      greaterThan(box.top + KezinSize.locationCardMedia / 2),
    );
    expect(kind.center.dy, lessThan(box.top + KezinSize.locationCardMedia));
  });

  testWidgets('RTL: kind pill and selected mark mirror', (tester) async {
    await pumpProduct(
      tester,
      _card(selected: true, onTap: () {}),
      width: 320,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    final box = tester.getRect(card);
    final kind = tester.getRect(find.text('Природа · парк'));
    final mark = tester.getRect(find.text('Выбрано'));
    expect(kind.center.dx, greaterThan(box.center.dx));
    expect(mark.center.dx, lessThan(box.center.dx));
  });

  productGoldens(
    'location_card_tile',
    () => Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: SizedBox(
        width: KezinSize.locationCardTileWidth,
        child: _card(picker: false),
      ),
    ),
    width: 320,
  );

  productGoldens(
    'location_card',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        _card(picker: false, onTap: () {}),
        _card(selected: true, onTap: () {}),
      ],
    ),
    width: 320,
  );
}

/// An empty string the compiler cannot fold, so asserts run at runtime.
String _runtimeEmpty() => List.filled(0, 'x').join();
