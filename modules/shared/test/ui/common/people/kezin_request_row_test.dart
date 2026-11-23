import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _type = 'Апелляция · KZ-2026-000123';
const _subject = 'Ограничение «только с одобрением»';
const _meta = 'Подана 9 нояб. · ответ до 12 нояб.';

const _labels = {
  KezinRequestStatus.underReview: 'На рассмотрении',
  KezinRequestStatus.approved: 'Одобрена',
  KezinRequestStatus.rejected: 'Отклонена',
  KezinRequestStatus.cancelled: 'Отозвана',
  KezinRequestStatus.done: 'Завершена',
};

KezinRequestRow _row(
  KezinRequestStatus status, {
  bool showDivider = true,
  VoidCallback? onTap,
  String? meta = _meta,
}) => KezinRequestRow(
  type: _type,
  subject: _subject,
  meta: meta,
  status: status,
  statusLabel: _labels[status] ?? '',
  showDivider: showDivider,
  onTap: onTap,
);

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();

  testWidgets('copy column: Figma styles, padding 12 · 16, gap 4', (
    tester,
  ) async {
    await pumpProduct(tester, _row(KezinRequestStatus.underReview));
    final type = tester.widget<Text>(find.text(_type));
    expect(type.style?.fontSize, theme.textTheme.labelMedium?.fontSize);
    expect(type.style?.fontWeight, theme.textTheme.labelMedium?.fontWeight);
    expect(type.style?.color, theme.colorScheme.onSurfaceVariant);
    final subject = tester.widget<Text>(find.text(_subject));
    expect(subject.style?.fontSize, theme.textTheme.bodyLarge?.fontSize);
    expect(subject.style?.color, theme.colorScheme.onSurface);
    final meta = tester.widget<Text>(find.text(_meta));
    expect(meta.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    final origin = tester.getTopLeft(find.byType(KezinRequestRow));
    expect(tester.getTopLeft(find.text(_type)) - origin, const Offset(16, 12));
    expect(
      tester.getTopLeft(find.text(_subject)).dy -
          tester.getBottomLeft(find.text(_type)).dy,
      4,
    );
  });

  testWidgets('status tone per Figma status', (tester) async {
    const tones = {
      KezinRequestStatus.underReview: KezinStatusTone.info,
      KezinRequestStatus.approved: KezinStatusTone.success,
      KezinRequestStatus.rejected: KezinStatusTone.error,
      KezinRequestStatus.cancelled: KezinStatusTone.neutral,
      KezinRequestStatus.done: KezinStatusTone.success,
    };
    for (final MapEntry(key: status, value: tone) in tones.entries) {
      await pumpProduct(tester, _row(status));
      final label = tester.widget<KezinStatusLabel>(
        find.byType(KezinStatusLabel),
      );
      expect(label.tone, tone, reason: '$status');
      expect(label.label, _labels[status], reason: '$status');
    }
  });

  testWidgets('divider unless the last row; no meta hides it', (
    tester,
  ) async {
    await pumpProduct(tester, _row(KezinRequestStatus.done));
    final divider = tester.widget<KezinDivider>(find.byType(KezinDivider));
    expect(divider.inset, KezinDividerInset.start);
    await pumpProduct(
      tester,
      _row(KezinRequestStatus.done, showDivider: false, meta: null),
    );
    expect(find.byType(KezinDivider), findsNothing);
    expect(find.text(_meta), findsNothing);
  });

  testWidgets('tap opens the request; arrow only when tappable', (
    tester,
  ) async {
    await pumpProduct(tester, _row(KezinRequestStatus.underReview));
    expect(find.byType(KezinIcon), findsNothing);
    expect(find.byType(KezinPressable), findsNothing);

    var taps = 0;
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      _row(KezinRequestStatus.underReview, onTap: () => taps++),
    );
    final arrow = tester.widget<KezinIcon>(find.byType(KezinIcon));
    expect(arrow.icon, KezinIcons.arrowForward);
    await tester.tap(find.text(_subject));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp(_subject))),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        label: '$_type\n$_subject\n$_meta\nНа рассмотрении',
      ),
    );
    handle.dispose();
  });

  testWidgets('unbounded width: Figma 408', (tester) async {
    await pumpProduct(tester, _row(KezinRequestStatus.done), width: null);
    expect(tester.getSize(find.byType(KezinRequestRow)).width, 408);
  });

  testWidgets('RTL: the arrow sits at the start edge and is mirrored', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _row(KezinRequestStatus.done, onTap: () {}),
      direction: TextDirection.rtl,
    );
    final arrow = tester.getRect(find.byType(KezinIcon));
    expect(
      arrow.left - tester.getRect(find.byType(KezinRequestRow)).left,
      16,
    );
    expect(arrow.right, lessThan(tester.getRect(find.text(_subject)).left));
    final flip = tester.widget<Transform>(
      find
          .ancestor(
            of: find.byType(KezinIcon),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(flip.transform.getRow(0).x, -1);
  });

  test('a status label is required', () {
    expect(
      () => KezinRequestRow(
        type: _type,
        subject: _subject,
        status: KezinRequestStatus.done,
        statusLabel: '',
      ),
      throwsAssertionError,
    );
  });

  productGoldens(
    'request_row',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final status in KezinRequestStatus.values)
          _row(
            status,
            onTap: () {},
            showDivider: status != KezinRequestStatus.values.last,
          ),
      ],
    ),
  );
}
