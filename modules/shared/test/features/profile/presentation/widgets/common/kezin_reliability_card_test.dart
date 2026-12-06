import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/profile/presentation/widgets/common/internal/kezin_attendance_meter.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _title = 'Ваша надёжность';
const _description =
    'Видна только вам. Вы пришли на 9 из 10 подтверждённых встреч.';

KezinReliabilityCard _card({
  KezinReliabilityState state = KezinReliabilityState.normal,
  int? meter = 9,
  String? action = 'Как считается',
  VoidCallback? onAction,
}) => KezinReliabilityCard(
  state: state,
  title: _title,
  value: '90 %',
  meterValue: meter,
  description: _description,
  actionLabel: action,
  onAction: onAction ?? () {},
);

/// Colours of the ten meter segments.
List<Color?> _segments(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(KezinAttendanceMeter),
      matching: find.byType(DecoratedBox),
    ),
  ))
    (box.decoration as BoxDecoration).color,
];

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final brand = theme.extension<KezinBrandColors>()?.brand;
  final card = find.byType(KezinReliabilityCard);

  testWidgets('normal: outline, padding 16, Figma styles, meter', (
    tester,
  ) async {
    await pumpProduct(tester, _card(), width: 358);
    final frame = tester.widget<DecoratedBox>(
      find.descendant(of: card, matching: find.byType(DecoratedBox)).first,
    );
    final shape = (frame.decoration as ShapeDecoration).shape;
    expect(shape, isA<RoundedRectangleBorder>());
    final border = shape as RoundedRectangleBorder;
    expect(border.side.color, theme.colorScheme.outlineVariant);
    expect(border.borderRadius, KezinShape.radiusLarge);
    expect(
      tester.getTopLeft(find.text(_title)).dx - tester.getTopLeft(card).dx,
      16,
    );
    final value = tester.widget<Text>(find.text('90 %'));
    expect(value.style?.fontSize, theme.textTheme.headlineSmall?.fontSize);
    expect(value.style?.color, theme.colorScheme.onSurface);
    expect(
      tester.widget<Text>(find.text(_title)).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    final description = tester.widget<Text>(find.text(_description));
    expect(description.style?.color, theme.colorScheme.onSurfaceVariant);
    final button = tester.widget<KezinButton>(find.byType(KezinButton));
    expect(button.type, KezinButtonType.text);
    expect(button.size, KezinButtonSize.small);
  });

  testWidgets('meter: filled Brand segments, 8 high, announced N из 10', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _card(meter: 4), width: 358);
    final colors = _segments(tester);
    expect(colors, hasLength(10));
    expect(colors.where((color) => color == brand), hasLength(4));
    expect(colors.skip(4), everyElement(theme.colorScheme.outlineVariant));
    expect(find.bySemanticsLabel('4 из 10'), findsOneWidget);
    handle.dispose();
    await pumpProduct(tester, _card(meter: 14), width: 358);
    expect(_segments(tester).where((color) => color == brand), hasLength(10));
  });

  testWidgets('restricted: value in Error; action reports', (tester) async {
    var actions = 0;
    await pumpProduct(
      tester,
      _card(
        state: KezinReliabilityState.restricted,
        action: 'Подробнее и обжаловать',
        onAction: () => actions++,
      ),
      width: 358,
    );
    expect(
      tester.widget<Text>(find.text('90 %')).style?.color,
      theme.colorScheme.error,
    );
    // Not by colour alone: the value is announced with the restriction.
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      find.bySemanticsLabel('90 %, действует ограничение'),
      findsOneWidget,
    );
    handle.dispose();
    await tester.tap(find.text('Подробнее и обжаловать'));
    expect(actions, 1);
  });

  testWidgets('no meter value and no action hide them; unbounded 358', (
    tester,
  ) async {
    await pumpProduct(tester, _card(meter: null, action: null), width: null);
    expect(find.byType(KezinAttendanceMeter), findsNothing);
    expect(find.byType(KezinButton), findsNothing);
    expect(tester.getSize(card).width, 358);
  });

  productGoldens(
    'reliability_card',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        _card(),
        _card(
          state: KezinReliabilityState.restricted,
          meter: 4,
          action: 'Подробнее и обжаловать',
        ),
      ],
    ),
    width: 358,
  );
}
