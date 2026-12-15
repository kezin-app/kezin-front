import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/events/presentation/widgets/common/internal/kezin_ticket_perforation.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/pixel_probe.dart';
import '../../../../../support/product_harness.dart';

const _title = 'На Көк-Жайлау вместе';

String _label(KezinEventCardStatus status) => switch (status) {
  KezinEventCardStatus.available => 'Осталось 4 места',
  KezinEventCardStatus.joined => 'Вы идёте',
  KezinEventCardStatus.requested => 'Заявка отправлена',
  KezinEventCardStatus.waitlisted => 'Лист ожидания: 2',
  KezinEventCardStatus.full => 'Лист ожидания',
  KezinEventCardStatus.cancelled => 'Встреча отменена',
};

KezinEventCard _card({
  KezinEventCardStatus status = KezinEventCardStatus.available,
  ImageProvider? cover,
  String? category = 'Походы',
  String? restriction = 'Только для женщин',
  String? organizer = 'Айдана К.',
  String? commercial = 'Коммерческая',
  bool saved = false,
  ValueChanged<bool>? onSave,
  VoidCallback? onOrganizerTap,
  VoidCallback? onTap,
  String title = _title,
  String? statusLabel,
}) => KezinEventCard(
  title: title,
  dateTime: '7 ноября · 08:00',
  day: '7',
  month: 'нояб',
  weekday: 'сб',
  status: status,
  statusLabel: statusLabel ?? _label(status),
  cover: cover,
  coverAlt: 'Горное озеро',
  categoryLabel: category,
  restrictionLabel: restriction,
  location: 'Алматы · Сбор у Медеу',
  participants: '8 из 12 участников',
  organizerName: organizer,
  organizerStats: '24 встречи · явка 80 %',
  commercialLabel: commercial,
  onOrganizerTap: onOrganizerTap,
  saved: saved,
  onSaveChanged: onSave,
  onTap: onTap,
);

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final card = find.byType(KezinEventCard);

  testWidgets('stub status tone per status', (tester) async {
    const tones = {
      KezinEventCardStatus.available: KezinStatusTone.warning,
      KezinEventCardStatus.joined: KezinStatusTone.success,
      KezinEventCardStatus.requested: KezinStatusTone.info,
      KezinEventCardStatus.waitlisted: KezinStatusTone.info,
      KezinEventCardStatus.full: KezinStatusTone.neutral,
      KezinEventCardStatus.cancelled: KezinStatusTone.error,
    };
    for (final MapEntry(key: status, value: tone) in tones.entries) {
      await pumpProduct(tester, _card(status: status), width: 358);
      final label = tester.widget<KezinStatusLabel>(
        find.widgetWithText(KezinStatusLabel, _label(status)),
      );
      expect(label.tone, tone, reason: '$status');
      expect(
        find.descendant(of: card, matching: find.byType(Opacity)),
        status == KezinEventCardStatus.cancelled
            ? findsOneWidget
            : findsNothing,
      );
    }
  });

  testWidgets('full card: Figma anatomy plus the category label', (
    tester,
  ) async {
    await pumpProduct(tester, _card(onSave: (_) {}), width: 358);
    expect(tester.getSize(card).width, 358);
    // The full body is taller than 140: the media grows with it, so the
    // texts never run below the media.
    final media = tester.getRect(find.byType(KezinCoverArt));
    expect(media.width, KezinSize.eventCardMedia.width);
    expect(media.height, greaterThan(KezinSize.eventCardMedia.height));
    final organizer = tester.getRect(find.byType(KezinAvatar));
    expect(media.bottom, greaterThanOrEqualTo(organizer.bottom));
    final title = tester.widget<Text>(find.text(_title));
    expect(title.maxLines, 2);
    expect(title.style?.fontSize, theme.textTheme.titleMedium?.fontSize);
    // Category first, then the restriction; both Neutral.
    final labels = tester
        .widgetList<KezinStatusLabel>(find.byType(KezinStatusLabel))
        .toList();
    expect(labels.map((label) => label.label), [
      'Походы',
      'Только для женщин',
      'Коммерческая',
      'Осталось 4 места',
    ]);
    expect(labels.take(3).map((label) => label.tone), [
      KezinStatusTone.neutral,
      KezinStatusTone.neutral,
      KezinStatusTone.neutral,
    ]);
    expect(find.byType(KezinTicketPerforation), findsOneWidget);
    expect(
      tester.getSize(find.byType(KezinTicketPerforation)).height,
      KezinSize.ticketPerforation,
    );
    expect(
      tester.widget<Text>(find.text('сб')).style?.color,
      theme.extension<KezinBrandColors>()?.brand,
    );
    expect(find.byType(KezinToggleIconButton), findsOneWidget);
    // No "18+" badge anywhere (everyone is 18+).
    expect(find.textContaining('18+'), findsNothing);
  });

  testWidgets('stub: date at the start edge, status at the end edge', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      for (final width in [358.0, 408.0]) {
        await pumpProduct(
          tester,
          _card(status: KezinEventCardStatus.joined),
          width: width,
          direction: direction,
        );
        final rect = tester.getRect(card);
        final day = tester.getRect(find.text('7'));
        final status = tester.getRect(
          find.widgetWithText(
            KezinStatusLabel,
            _label(KezinEventCardStatus.joined),
          ),
        );
        final ltr = direction == TextDirection.ltr;
        final reason = '$direction, $width';
        expect(
          ltr ? day.left - rect.left : rect.right - day.right,
          KezinSpacing.spacing16,
          reason: reason,
        );
        expect(
          ltr ? rect.right - status.right : status.left - rect.left,
          KezinSpacing.spacing16,
          reason: reason,
        );
        expect(
          day.center.dy,
          tester.getCenter(find.text('нояб')).dy,
          reason: reason,
        );
      }
    }
  });

  testWidgets('optional parts hide; no Save without onSaveChanged', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _card(category: null, restriction: '', organizer: null, commercial: null),
      width: 358,
    );
    expect(find.byType(KezinToggleIconButton), findsNothing);
    expect(find.byType(KezinAvatar), findsNothing);
    expect(find.byType(KezinStatusLabel), findsOneWidget);
    // A short body keeps the media at its minimum size.
    expect(
      tester.getSize(find.byType(KezinCoverArt)),
      KezinSize.eventCardMedia,
    );
  });

  testWidgets('Save toggles; card and organizer tap; guest organizer inert', (
    tester,
  ) async {
    bool? saved;
    var taps = 0;
    var organizer = 0;
    await pumpProduct(
      tester,
      _card(
        onSave: (value) => saved = value,
        onTap: () => taps++,
        onOrganizerTap: () => organizer++,
      ),
      width: 358,
    );
    await tester.tap(find.byType(KezinToggleIconButton));
    expect(saved, isTrue);
    expect(taps, 0);
    await tester.tap(find.text('Айдана К.'));
    expect((taps, organizer), (0, 1));
    await tester.tap(find.text(_title));
    expect(taps, 1);
    // Guest: organizer shown, not a button.
    await pumpProduct(tester, _card(onTap: () => taps++), width: 358);
    expect(find.text('Айдана К.'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Айдана К.'),
        matching: find.byType(KezinPressable),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Айдана К.'));
    expect(taps, 2);
  });

  testWidgets('keyboard: card, organizer and Save are separate Tab stops', (
    tester,
  ) async {
    var taps = 0;
    var organizer = 0;
    final saves = <bool>[];
    await pumpProduct(
      tester,
      _card(
        saved: true,
        onSave: saves.add,
        onTap: () => taps++,
        onOrganizerTap: () => organizer++,
      ),
      width: 358,
    );
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }
    expect((taps, organizer), (1, 1));
    expect(saves, [false]);
  });

  testWidgets('null onTap: static card; broken cover falls back to art', (
    tester,
  ) async {
    await pumpProduct(tester, _card(cover: brokenPhoto), width: 358);
    expect(find.byType(KezinPressable), findsNothing);
    expect(find.byType(KezinCoverArt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('photo cover; unbounded width is 358', (tester) async {
    await pumpProduct(tester, _card(cover: testPhoto), width: null);
    expect(find.byType(KezinCoverArt), findsNothing);
    expect(tester.getSize(card).width, 358);
  });

  testWidgets('long Kazakh title and texts at 320 × 2 do not overflow', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _card(
        title:
            'Көк-Жайлауға бірге жаяу серуен және тау көлдерін аралау '
            'бойынша ұзақ кездесу',
        onSave: (_) {},
        onTap: () {},
        onOrganizerTap: () {},
      ),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long status takes its own line and wraps in full', (
    tester,
  ) async {
    const reason =
        'Бас тартылды: ұйымдастырушы ауырып қалып, кездесуді өткізе '
        'алмайды';
    await pumpProduct(
      tester,
      _card(status: KezinEventCardStatus.cancelled, statusLabel: reason),
      width: 358,
    );
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text(reason));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    expect(
      tester.getTopLeft(find.text(reason)).dy,
      greaterThan(tester.getBottomLeft(find.text('7')).dy),
    );
  });

  testWidgets('RTL lays out without errors', (tester) async {
    await pumpProduct(
      tester,
      _card(onSave: (_) {}),
      width: 358,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byType(KezinToggleIconButton)).dx,
      lessThan(tester.getCenter(find.byType(KezinCoverArt)).dx),
    );
  });

  testWidgets('cancelled: only the media dims; texts keep their colours', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _card(status: KezinEventCardStatus.cancelled),
      width: 358,
    );
    final dimmed = find.ancestor(
      of: find.byType(KezinCoverArt),
      matching: find.byType(Opacity),
    );
    expect(dimmed, findsOneWidget);
    expect(tester.widget<Opacity>(dimmed).opacity, KezinState.cancelledCard);
    expect(
      find.ancestor(of: find.text(_title), matching: find.byType(Opacity)),
      findsNothing,
    );
    expect(
      tester.widget<Text>(find.text(_title)).style?.color,
      theme.colorScheme.onSurface,
    );
  });

  testWidgets('cancelled: announced, still opens the event, Save works', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    bool? saved;
    await pumpProduct(
      tester,
      _card(
        status: KezinEventCardStatus.cancelled,
        saved: true,
        onSave: (value) => saved = value,
        onTap: () => taps++,
      ),
      width: 358,
    );
    expect(
      find.bySemanticsLabel(RegExp('Горное озеро\nВстреча отменена\n7 ноября')),
      findsOneWidget,
    );
    await tester.tap(find.text(_title));
    await tester.tap(find.byType(KezinToggleIconButton));
    expect(taps, 1);
    expect(saved, isFalse);
    handle.dispose();
  });

  testWidgets('without the organizer the Commercial label still shows', (
    tester,
  ) async {
    await pumpProduct(tester, _card(organizer: null), width: 358);
    expect(find.byType(KezinAvatar), findsNothing);
    expect(find.text('Коммерческая'), findsOneWidget);
    final labels = tester
        .widgetList<KezinStatusLabel>(find.byType(KezinStatusLabel))
        .map((label) => label.label);
    expect(labels, [
      'Походы',
      'Только для женщин',
      'Коммерческая',
      'Осталось 4 места',
    ]);
  });

  testWidgets('semantics: card, organizer and Save are separate nodes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      _card(onSave: (_) {}, onTap: () {}, onOrganizerTap: () {}),
      width: 358,
    );
    final cardNode = tester.getSemantics(
      find.bySemanticsLabel(RegExp('7 ноября · 08:00')).first,
    );
    expect(cardNode.label, contains(_title));
    expect(cardNode.label, contains('Осталось 4 места'));
    expect(cardNode.label, isNot(contains('Айдана К.')));
    expect(
      cardNode,
      isSemantics(isButton: true, hasTapAction: true, isFocusable: true),
    );
    final organizerNode = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Айдана К.')),
    );
    expect(organizerNode, isSemantics(isButton: true, hasTapAction: true));
    expect(organizerNode.label, contains('24 встречи · явка 80 %'));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Сохранить встречу')),
      isSemantics(hasToggledState: true, isToggled: false, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('notches are holes: a non-Surface background shows through', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      Builder(
        builder: (context) => ColoredBox(
          color: context.kezinColors.primary,
          child: Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing16),
            child: _card(onTap: () {}),
          ),
        ),
      ),
      width: 390,
    );
    final probe = await PixelProbe.capture(tester);
    final perforation = tester.getRect(find.byType(KezinTicketPerforation));
    final y = perforation.center.dy;
    expect(
      probe.at(Offset(perforation.left + 3, y)),
      closeToColor(theme.colorScheme.primary),
    );
    expect(
      probe.at(Offset(perforation.right - 3, y)),
      closeToColor(theme.colorScheme.primary),
    );
    // Beside the notch the card fill and the stub tint stay.
    expect(
      probe.at(Offset(perforation.center.dx + 2, perforation.top + 3)),
      closeToColor(theme.colorScheme.surfaceContainerLowest),
    );
    expect(
      probe.at(Offset(perforation.center.dx + 2, perforation.bottom - 3)),
      closeToColor(theme.colorScheme.surfaceContainer),
    );
  });

  productGoldens(
    'event_card',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        _card(saved: true, onSave: (_) {}, onTap: () {}),
        _card(
          status: KezinEventCardStatus.joined,
          category: null,
          restriction: null,
          commercial: null,
          onTap: () {},
        ),
        _card(
          status: KezinEventCardStatus.cancelled,
          organizer: null,
          onTap: () {},
        ),
      ],
    ),
    width: 358,
  );
}
