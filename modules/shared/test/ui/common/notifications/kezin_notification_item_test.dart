import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _event = 'На Көк-Жайлау вместе';

KezinNotificationItem _item(
  KezinNotificationType type, {
  bool read = false,
  String? event = _event,
  VoidCallback? onTap,
}) => KezinNotificationItem(
  type: type,
  title: switch (type) {
    KezinNotificationType.reminder => 'Подтвердите участие',
    KezinNotificationType.update => 'Место сбора изменилось',
    KezinNotificationType.invitation => 'Вас приглашают на встречу',
    KezinNotificationType.request => 'Заявка одобрена',
    KezinNotificationType.chat => 'Новое сообщение в чате',
    KezinNotificationType.account => 'Вход с нового устройства',
  },
  eventTitle: event,
  message: 'Встреча начнётся через час. Организатор ждёт вашего ответа.',
  time: '5 минут назад',
  read: read,
  onTap: onTap,
);

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final item = find.byType(KezinNotificationItem);

  Color? fillOf(WidgetTester tester) {
    final ink = tester.widget<Ink>(
      find.descendant(of: item, matching: find.byType(Ink)),
    );
    return (ink.decoration as BoxDecoration?)?.color;
  }

  testWidgets('unread: Surface Container, title/medium, Primary dot', (
    tester,
  ) async {
    await pumpProduct(tester, _item(KezinNotificationType.reminder));
    expect(fillOf(tester), theme.colorScheme.surfaceContainer);
    expect(
      tester.widget<Text>(find.text('Подтвердите участие')).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsOneWidget,
    );
    final icon = tester.widget<KezinIcon>(find.byType(KezinIcon));
    expect(icon.icon, KezinIcons.clock);
    // Padding 16.
    expect(
      tester.getTopLeft(find.byType(KezinIcon)) - tester.getTopLeft(item),
      const Offset(16, 16),
    );
  });

  testWidgets('read: Surface, label/large, no dot', (tester) async {
    await pumpProduct(
      tester,
      _item(KezinNotificationType.update, read: true),
    );
    expect(fillOf(tester), theme.colorScheme.surface);
    expect(
      tester.widget<Text>(find.text('Место сбора изменилось')).style?.fontSize,
      theme.textTheme.labelLarge?.fontSize,
    );
    expect(
      find.descendant(of: item, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
  });

  test('a glyph per BRQ-10 group', () {
    expect(
      {for (final type in KezinNotificationType.values) type: type.icon},
      {
        KezinNotificationType.reminder: KezinIcons.clock,
        KezinNotificationType.update: KezinIcons.mapPin,
        KezinNotificationType.invitation: KezinIcons.person,
        KezinNotificationType.request: KezinIcons.info,
        KezinNotificationType.chat: KezinIcons.chatsOutline,
        KezinNotificationType.account: KezinIcons.settings,
      },
    );
  });

  testWidgets('tap opens; unread is announced; no event hides the line', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpProduct(
      tester,
      _item(KezinNotificationType.invitation, event: '', onTap: () => taps++),
    );
    expect(find.text(_event), findsNothing);
    await tester.tap(item);
    expect(taps, 1);
    // One button that reads the texts and the unread state.
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('приглашают.*Не прочитано', dotAll: true)),
    );
    expect(node, isSemantics(hasTapAction: true, isButton: true));
    await pumpProduct(
      tester,
      _item(KezinNotificationType.invitation, read: true, onTap: () {}),
    );
    expect(find.bySemanticsLabel(RegExp('Не прочитано')), findsNothing);
    handle.dispose();
  });

  testWidgets('without onTap the item is static; unbounded 560', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _item(KezinNotificationType.chat),
      width: null,
    );
    expect(find.byType(KezinPressable), findsNothing);
    expect(tester.getSize(item).width, KezinSize.productPanelWidth);
  });

  testWidgets('RTL and 320 × 2 Kazakh do not overflow', (tester) async {
    await pumpProduct(
      tester,
      _item(KezinNotificationType.reminder, onTap: () {}),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(item).dx -
          tester.getTopRight(find.byType(KezinIcon)).dx,
      16,
    );
    await pumpProduct(
      tester,
      const KezinNotificationItem(
        type: KezinNotificationType.reminder,
        title: 'Қатысуды растаңыз',
        eventTitle: 'Көк-Жайлауға бірге',
        message:
            'Кездесу бір сағаттан кейін басталады. '
            'Ұйымдастырушы жауабыңызды күтеді.',
        time: '5 минут бұрын',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'notification_item',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        _item(KezinNotificationType.reminder, onTap: () {}),
        _item(KezinNotificationType.update, read: true, onTap: () {}),
        _item(KezinNotificationType.invitation, onTap: () {}),
      ],
    ),
    width: 560,
  );
}
