import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

/// BRQ-01 R8 / A11 copy: the exact retry time, not Figma's "a minute".
KezinOtpLimitDialog _dialog({
  KezinOtpLimitLayout layout = KezinOtpLimitLayout.panel,
  bool ready = false,
  VoidCallback? onRetry,
  VoidCallback? onBack,
}) => layout == KezinOtpLimitLayout.content
    ? KezinOtpLimitDialog(
        layout: layout,
        message:
            'Новый код можно запросить через час. '
            'Уже отправленный код больше не действует.',
        timer: ready ? 'Можно повторить' : 'Повторить через 59:12',
        ready: ready,
      )
    : KezinOtpLimitDialog(
        layout: layout,
        title: 'Слишком много попыток',
        message:
            'Новый код можно запросить через час. '
            'Уже отправленный код больше не действует.',
        timer: ready ? 'Можно повторить' : 'Повторить через 59:12',
        ready: ready,
        retryLabel: 'Повторить',
        onRetry: onRetry ?? () {},
        backLabel: 'Назад к вводу номера',
        onBack: onBack ?? () {},
      );

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final scheme = theme.colorScheme;

  testWidgets('panel waiting: badge, title, centred texts, Retry disabled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _dialog(), width: 392);
    final badge = find.byType(DecoratedBox).first;
    expect(tester.getSize(badge), const Size.square(64));
    expect(
      (tester.widget<DecoratedBox>(badge).decoration as ShapeDecoration).color,
      scheme.error.withValues(alpha: KezinState.badgeTint),
    );
    final glyph = tester.widget<KezinIcon>(find.byType(KezinIcon));
    expect(
      (glyph.icon, glyph.size, glyph.color),
      (
        KezinIcons.error,
        KezinSize.overlayStatusIcon,
        scheme.error,
      ),
    );
    expect(
      tester.getSemantics(find.text('Слишком много попыток')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.widget<Text>(find.text('Повторить через 59:12')).textAlign,
      TextAlign.center,
    );
    final buttons = tester
        .widgetList<KezinButton>(find.byType(KezinButton))
        .toList();
    expect(buttons.map((button) => button.type), [
      KezinButtonType.primary,
      KezinButtonType.text,
    ]);
    expect(buttons.first.onPressed, isNull);
    expect(tester.getSize(find.byType(KezinButton).first).width, 392);
    handle.dispose();
  });

  testWidgets('panel ready: Retry enabled; Back always', (tester) async {
    final calls = <String>[];
    await pumpProduct(
      tester,
      _dialog(
        ready: true,
        onRetry: () => calls.add('retry'),
        onBack: () => calls.add('back'),
      ),
    );
    await tester.tap(find.text('Повторить'));
    await tester.tap(find.text('Назад к вводу номера'));
    expect(calls, ['retry', 'back']);
  });

  testWidgets('content: no title, no buttons; unbounded 392', (tester) async {
    await pumpProduct(
      tester,
      _dialog(layout: KezinOtpLimitLayout.content),
      width: null,
    );
    expect(find.text('Слишком много попыток'), findsNothing);
    expect(find.byType(KezinButton), findsNothing);
    expect(
      tester.getSize(find.byType(KezinOtpLimitDialog)).width,
      KezinSize.productSheetWidth,
    );
  });

  testWidgets('announces once when retry becomes ready; timer not live', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _dialog());
    expect(
      tester.getSemantics(find.text('Повторить через 59:12')),
      isNot(isSemantics(isLiveRegion: true)),
    );
    tester.takeAnnouncements();
    await pumpProduct(tester, _dialog(ready: true));
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement('Можно повторить'),
    ]);
    await pumpProduct(tester, _dialog(ready: true));
    expect(tester.takeAnnouncements(), isEmpty);
    handle.dispose();
  });

  test('the content layout takes no title or actions', () {
    expect(
      () => KezinOtpLimitDialog(
        layout: KezinOtpLimitLayout.content,
        title: 'Слишком много попыток',
        message: 'm',
        timer: 't',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('320 × 2 Kazakh wraps without overflow', (tester) async {
    await pumpProduct(
      tester,
      KezinOtpLimitDialog(
        title: 'Әрекеттер тым көп',
        message:
            'Жаңа кодты бір сағаттан кейін сұрауға болады. '
            'Жіберілген код енді жарамайды.',
        timer: '59:12 кейін қайталау',
        retryLabel: 'Қайталау',
        onRetry: () {},
        backLabel: 'Нөмірді енгізуге оралу',
        onBack: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'otp_limit_dialog',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing32,
      children: [
        _dialog(),
        _dialog(layout: KezinOtpLimitLayout.content, ready: true),
      ],
    ),
    width: 392,
  );
}
