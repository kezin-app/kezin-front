import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _event = 'На Көк-Жайлау вместе';

/// Copy in the «вы» register (decision A3); Expired opens the event, never
/// a private message (decision A2).
(String, String, String) _copyOf(KezinAttendanceStatus status) =>
    switch (status) {
      KezinAttendanceStatus.pending => (
        'Встреча через 60 минут',
        'Подтвердите участие, чтобы организатор знал, кого ждать.',
        'Да, я иду',
      ),
      KezinAttendanceStatus.confirmed => (
        'Вы идёте на встречу',
        'Организатор получил подтверждение. До встречи у Медеу!',
        'Открыть встречу',
      ),
      KezinAttendanceStatus.expired => (
        'Время ответа истекло',
        'Подтвердить участие уже нельзя.',
        'Открыть встречу',
      ),
    };

KezinAttendanceConfirmation _prompt(
  KezinAttendanceStatus status, {
  String? primary,
  String? secondary = 'Не смогу прийти',
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
}) {
  final (title, body, action) = _copyOf(status);
  return KezinAttendanceConfirmation(
    status: status,
    title: title,
    eventTitle: _event,
    body: body,
    deadline: 'Ответить до 08:00',
    primaryLabel: primary ?? action,
    onPrimary: onPrimary ?? () {},
    secondaryLabel: secondary,
    onSecondary: onSecondary ?? () {},
  );
}

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final prompt = find.byType(KezinAttendanceConfirmation);

  testWidgets('pending: Figma frame, deadline pill and two buttons', (
    tester,
  ) async {
    var confirm = 0;
    var leave = 0;
    await pumpProduct(
      tester,
      _prompt(
        KezinAttendanceStatus.pending,
        onPrimary: () => confirm++,
        onSecondary: () => leave++,
      ),
      width: 358,
    );
    final frame = tester.widget<DecoratedBox>(
      find.descendant(of: prompt, matching: find.byType(DecoratedBox)).first,
    );
    final decoration = frame.decoration as ShapeDecoration;
    expect(decoration.color, theme.colorScheme.surfaceContainer);
    expect(
      tester.getTopLeft(find.byType(KezinIcon).first).dx -
          tester.getTopLeft(prompt).dx,
      24,
    );
    expect(
      tester.getSize(find.byType(KezinIcon).first),
      const Size.square(KezinSize.iconLarge),
    );
    expect(find.text('Ответить до 08:00'), findsOneWidget);
    final buttons = tester
        .widgetList<KezinButton>(find.byType(KezinButton))
        .toList();
    expect(buttons.map((button) => button.type), [
      KezinButtonType.primary,
      KezinButtonType.outlined,
    ]);
    expect(
      buttons.map((button) => button.size),
      everyElement(
        KezinButtonSize.small,
      ),
    );
    // Full width.
    expect(
      tester.getSize(find.byType(KezinButton).first).width,
      358 - 48,
    );
    await tester.tap(find.text('Да, я иду'));
    await tester.tap(find.text('Не смогу прийти'));
    expect((confirm, leave), (1, 1));
    expect(
      tester
          .widget<Text>(find.text(_copyOf(KezinAttendanceStatus.pending).$1))
          .style
          ?.fontSize,
      theme.textTheme.titleLarge?.fontSize,
    );
  });

  testWidgets('other statuses: one button, no deadline, glyph per status', (
    tester,
  ) async {
    const glyphs = {
      KezinAttendanceStatus.confirmed: KezinIcons.statusSuccess,
      KezinAttendanceStatus.expired: KezinIcons.warning,
    };
    for (final MapEntry(key: status, value: glyph) in glyphs.entries) {
      await pumpProduct(tester, _prompt(status), width: 358);
      expect(find.byType(KezinButton), findsOneWidget, reason: '$status');
      expect(find.text('Ответить до 08:00'), findsNothing);
      expect(find.text('Не смогу прийти'), findsNothing);
      expect(
        tester.widget<KezinIcon>(find.byType(KezinIcon).first).icon,
        glyph,
      );
    }
    // Expired never offers a private message.
    expect(find.text('Открыть встречу'), findsOneWidget);
  });

  testWidgets('missing label or callback hides the button; unbounded 358', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _prompt(KezinAttendanceStatus.pending, primary: '', secondary: null),
      width: null,
    );
    expect(find.byType(KezinButton), findsNothing);
    expect(tester.getSize(prompt).width, 358);
    final (title, body, action) = _copyOf(KezinAttendanceStatus.pending);
    await pumpProduct(
      tester,
      KezinAttendanceConfirmation(
        status: KezinAttendanceStatus.pending,
        title: title,
        eventTitle: _event,
        body: body,
        primaryLabel: action,
        secondaryLabel: 'Не смогу прийти',
        onSecondary: () {},
      ),
      width: 358,
    );
    expect(find.byType(KezinButton), findsOneWidget);
    expect(find.text(action), findsNothing);
  });

  testWidgets('the title is a header', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _prompt(KezinAttendanceStatus.confirmed));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Вы идёте на встречу')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('RTL: glyph at the start (right), buttons full width', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _prompt(KezinAttendanceStatus.pending),
      width: 358,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    final glyph = tester.getRect(find.byType(KezinIcon).first);
    final box = tester.getRect(prompt);
    expect(box.right - glyph.right, 24);
    expect(
      tester.getSize(find.byType(KezinButton).first).width,
      358 - 48,
    );
  });

  test('Declined is not a status (BRQ-05 4.6)', () {
    expect(KezinAttendanceStatus.values.map((status) => status.name), [
      'pending',
      'confirmed',
      'expired',
    ]);
  });

  testWidgets('320 × 2 and Kazakh copy do not overflow', (tester) async {
    await pumpProduct(
      tester,
      const KezinAttendanceConfirmation(
        status: KezinAttendanceStatus.pending,
        title: 'Кездесуге 60 минут қалды',
        eventTitle: 'Көк-Жайлауға бірге',
        body: 'Ұйымдастырушы кімді күтетінін білуі үшін қатысуды растаңыз.',
        deadline: '08:00-ге дейін жауап беріңіз',
        primaryLabel: 'Иә, барамын',
        secondaryLabel: 'Келе алмаймын',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'attendance_confirmation',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        for (final status in KezinAttendanceStatus.values) _prompt(status),
      ],
    ),
    width: 358,
  );
}
