import 'dart:ui' show Tristate;

import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

/// A stretched column, the way a screen gives a list its width.
Widget _stretched(Widget child) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [child],
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).kezinColors;

/// Records how often a callback ran and with what.
class _Calls<T> {
  final List<T> values = [];
  void add(T value) => values.add(value);
}

void main() {
  group('KezinSettingsRow', () {
    testWidgets('layout: min 56, padding 8 · 16, leading 28 / 20, gap 12', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Мой профиль',
          leadingIcon: KezinIcons.person,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final row = tester.getRect(find.byType(KezinSettingsRow));
      expect(row.height, 56);
      expect(row.width, 440);
      final icons = tester.widgetList<KezinIcon>(find.byType(KezinIcon));
      final leading = icons.first;
      expect(leading.icon, KezinIcons.person);
      expect(leading.size, KezinSize.settingsLeadingIcon);
      expect(leading.color, _scheme(tester).primary);
      final leadingRect = tester.getRect(find.byWidget(leading));
      expect(leadingRect.left - row.left, 16 + 4);
      final title = tester.getRect(find.text('Мой профиль'));
      expect(title.left - row.left, 16 + 28 + 12);
      final chevron = icons.last;
      expect(chevron.icon, KezinIcons.arrowForward);
      expect(chevron.size, KezinSize.settingsChevron);
      expect(chevron.color, _scheme(tester).outline);
      expect(row.right - tester.getRect(find.byWidget(chevron)).right, 16);
      expect(
        tester.widget<Text>(find.text('Мой профиль')).style?.fontSize,
        tester
            .element(find.byType(Material).first)
            .kezinText
            .bodyLarge
            ?.fontSize,
      );
    });

    testWidgets('a leading tone draws the icon on a 32 tonal tile', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Язык',
          leadingIcon: KezinIcons.text,
          leadingTone: KezinSettingsLeadingTone.tertiary,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final icon = tester.widget<KezinIcon>(find.byType(KezinIcon).first);
      expect(icon.color, scheme.onTertiaryContainer);
      final tile = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(KezinIcon).first,
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (tile.decoration as ShapeDecoration).color,
        scheme.tertiaryContainer,
      );
      final tileRect = tester.getRect(
        find
            .ancestor(
              of: find.byType(KezinIcon).first,
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(tileRect.size, const Size.square(KezinSize.settingsLeadingTile));
      // The row keeps its 56 height.
      expect(tester.getRect(find.byType(KezinSettingsRow)).height, 56);
    });

    testWidgets('grows for a description and for the switch', (tester) async {
      await pumpAction(
        tester,
        const KezinSettingsRow(
          title: 'Заголовок',
          description: 'Дополнительное пояснение',
          accessory: KezinSettingsAccessory.none,
        ),
        layout: _stretched,
      );
      expect(
        tester.getSize(find.byType(KezinSettingsRow)).height,
        24 + 2 + 16 + 16,
      );
      final title = tester.getRect(find.text('Заголовок'));
      final description = tester.getRect(find.text('Дополнительное пояснение'));
      expect(description.top - title.bottom, 2);

      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Уведомления',
          accessory: KezinSettingsAccessory.toggle,
          onSwitchChanged: (_) {},
        ),
        layout: _stretched,
      );
      expect(tester.getSize(find.byType(KezinSettingsRow)).height, 48 + 16);
      expect(tester.getSize(find.byType(KezinSwitch)), const Size(64, 48));
    });

    testWidgets('a navigation row fires once from anywhere on it', (
      tester,
    ) async {
      var taps = 0;
      await pumpAction(
        tester,
        KezinSettingsRow(title: 'Язык', onTap: () => taps++),
        layout: _stretched,
      );
      await tester.tap(find.text('Язык'));
      await tester.tapAt(
        tester.getTopRight(find.byType(KezinSettingsRow)) + const Offset(-4, 4),
      );
      expect(taps, 2);
    });

    testWidgets('the switch toggles alone and never fires the row', (
      tester,
    ) async {
      final toggles = _Calls<bool>();
      var taps = 0;
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Уведомления',
          accessory: KezinSettingsAccessory.toggle,
          onSwitchChanged: toggles.add,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.byType(KezinSwitch));
      expect(toggles.values, [true]);
      expect(taps, 0);
      await tester.tap(find.text('Уведомления'));
      expect(toggles.values, [true]);
      expect(taps, 1);
    });

    testWidgets('without onTap the whole switch row toggles, once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final toggles = _Calls<bool>();
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Уведомления',
          accessory: KezinSettingsAccessory.toggle,
          selected: true,
          onSwitchChanged: toggles.add,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Уведомления'));
      await tester.tap(find.byType(KezinSwitch));
      expect(toggles.values, [false, false]);
      expect(
        find.bySemanticsLabel('Уведомления'),
        findsOneWidget,
        reason: 'the row is the only node',
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Уведомления')),
        matchesSemantics(
          label: 'Уведомления',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasToggledState: true,
          isToggled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('check rows select and announce the selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      String? value = 'ru';
      await pumpAction(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final code in ['kk', 'ru', 'en'])
                KezinSettingsRow(
                  title: code,
                  accessory: KezinSettingsAccessory.check,
                  selected: value == code,
                  onTap: () => setState(() => value = code),
                ),
            ],
          ),
        ),
        layout: (child) => child,
      );
      expect(find.byType(KezinIcon), findsOneWidget);
      await tester.tap(find.text('en'));
      await tester.pump();
      expect(value, 'en');
      final check = tester.getRect(find.byType(KezinIcon));
      expect(check.center.dy, tester.getCenter(find.text('en')).dy);
      expect(
        tester.getSemantics(find.bySemanticsLabel('en')),
        matchesSemantics(
          label: 'en',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('kk'))
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('a loading row ignores taps and shows the 20 dp spinner', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Русский',
          accessory: KezinSettingsAccessory.check,
          selected: true,
          loading: true,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Русский'));
      expect(taps, 0);
      expect(find.byType(KezinIcon), findsNothing);
      expect(
        tester.getSize(find.byType(CircularProgressIndicator)),
        const Size.square(KezinSize.progressCircular),
      );
      expect(find.bySemanticsLabel('Русский'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Русский')).value,
        'Loading',
      );
      handle.dispose();
    });

    testWidgets('disabled ignores input, also on the switch', (tester) async {
      final toggles = _Calls<bool>();
      var taps = 0;
      for (final accessory in KezinSettingsAccessory.values) {
        await pumpAction(
          tester,
          KezinSettingsRow(
            title: 'Строка',
            accessory: accessory,
            enabled: false,
            onSwitchChanged: toggles.add,
            onTap: () => taps++,
          ),
          layout: _stretched,
        );
        await tester.tap(find.text('Строка'));
        if (accessory == KezinSettingsAccessory.toggle) {
          await tester.tap(find.byType(KezinSwitch), warnIfMissed: false);
        }
        expect(
          tester
              .widget<Opacity>(
                find.ancestor(
                  of: find.text('Строка'),
                  matching: find.byType(Opacity),
                ),
              )
              .opacity,
          KezinState.disabledContent,
        );
      }
      expect(taps, 0);
      expect(toggles.values, isEmpty);
    });

    testWidgets('destructive tone draws the icon and title in Error', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Удалить аккаунт',
          leadingIcon: KezinIcons.trash,
          accessory: KezinSettingsAccessory.none,
          tone: KezinActionTone.destructive,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(
        tester.widget<KezinIcon>(find.byType(KezinIcon)).color,
        scheme.error,
      );
      expect(
        tester.widget<Text>(find.text('Удалить аккаунт')).style?.color,
        scheme.error,
      );
    });

    testWidgets('value and badge; announces title, description and value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinSettingsRow(
          title: 'Сообщения',
          description: 'Новые',
          value: '2',
          badge: const KezinBadge.count(5),
          onTap: () {},
        ),
        layout: _stretched,
      );
      final value = tester.getRect(find.text('2'));
      final badge = tester.getRect(find.byType(KezinBadge));
      expect(badge.left - value.right, 12);
      expect(
        tester.widget<Text>(find.text('2')).style?.color,
        _scheme(tester).onSurfaceVariant,
      );
      expect(
        find.bySemanticsLabel(RegExp('Сообщения\nНовые\n2\n5')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('no overflow at 320 and 1440 with text scale 2', (
      tester,
    ) async {
      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          KezinListGroup(
            header: longLabel,
            footer: longLabel,
            children: [
              KezinSettingsRow(
                title: longLabel,
                description: longLabel,
                leadingIcon: KezinIcons.bell,
                value: longLabel,
                badge: const KezinBadge.count(120),
                onTap: () {},
              ),
              KezinSettingsRow(
                title: longLabel,
                accessory: KezinSettingsAccessory.toggle,
                onSwitchChanged: (_) {},
              ),
              KezinListAction(
                title: longLabel,
                icon: KezinIcons.camera,
                onPressed: () {},
              ),
            ],
          ),
          width: width,
          textScale: 2,
          layout: (child) => SingleChildScrollView(child: child),
        );
        expect(tester.takeException(), isNull, reason: '$width');
        // The value ellipsizes within half the row; titles wrap.
        final valueText = find.text(longLabel).at(3);
        expect(
          tester.renderObject<RenderParagraph>(valueText).didExceedMaxLines,
          isTrue,
        );
        expect(
          tester.getSize(valueText).width,
          lessThanOrEqualTo((width - 32) / 2),
        );
      }
    });
  });

  group('KezinListAction', () {
    testWidgets('Primary or Error icon and text, up to two lines', (
      tester,
    ) async {
      for (final tone in KezinActionTone.values) {
        var taps = 0;
        await pumpAction(
          tester,
          KezinListAction(
            title: 'Изменить фото профиля',
            icon: KezinIcons.camera,
            tone: tone,
            onPressed: () => taps++,
          ),
          layout: _stretched,
        );
        final scheme = _scheme(tester);
        final color = tone == KezinActionTone.destructive
            ? scheme.error
            : scheme.primary;
        expect(tester.widget<KezinIcon>(find.byType(KezinIcon)).color, color);
        final text = tester.widget<Text>(find.text('Изменить фото профиля'));
        expect(text.style?.color, color);
        expect(text.maxLines, 2);
        expect(tester.getSize(find.byType(KezinListAction)).height, 56);
        await tester.tap(find.byType(KezinListAction));
        expect(taps, 1);
      }
    });

    testWidgets('null onPressed is disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinListAction(title: 'Выйти', onPressed: null),
        layout: _stretched,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Выйти')),
        matchesSemantics(
          label: 'Выйти',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });
  });

  group('KezinListItem', () {
    testWidgets('layout: min 48, padding 8 · 12, gap 12, Corner 12', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinListItem(
          label: 'Раздел',
          icon: KezinIcons.feedOutline,
          trailingIcon: KezinIcons.arrowForward,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final row = tester.getRect(find.byType(KezinListItem));
      expect(row.height, 48);
      final icons = find.byType(KezinIcon);
      final leading = tester.getRect(icons.first);
      expect(leading.size, const Size.square(24));
      expect(leading.left - row.left, 12);
      expect(tester.getRect(find.text('Раздел')).left - leading.right, 12);
      expect(row.right - tester.getRect(icons.last).right, 12);
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(KezinListItem),
          matching: find.byType(Material),
        ),
      );
      expect(material.shape, KezinShape.shapeMedium);
    });

    testWidgets('selected uses the filled icon and Primary', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinListItem(
          label: 'Лента',
          description: 'Дополнительная информация',
          icon: KezinIcons.feedOutline,
          selectedIcon: KezinIcons.feedFilled,
          selected: true,
          onTap: () {},
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final icon = tester.widget<KezinIcon>(find.byType(KezinIcon));
      expect(icon.icon, KezinIcons.feedFilled);
      expect(icon.color, scheme.primary);
      expect(
        tester.widget<Text>(find.text('Лента')).style?.color,
        scheme.primary,
      );
      expect(tester.getSize(find.byType(KezinListItem)).height, 56);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(RegExp('^Лента')))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      handle.dispose();
    });

    testWidgets('disabled ignores taps', (tester) async {
      var taps = 0;
      await pumpAction(
        tester,
        KezinListItem(
          label: 'Раздел',
          icon: KezinIcons.feedOutline,
          enabled: false,
          onTap: () => taps++,
        ),
        layout: _stretched,
      );
      await tester.tap(find.text('Раздел'));
      expect(taps, 0);
    });
  });

  group('KezinListGroup', () {
    for (final count in [1, 2, 5]) {
      testWidgets('$count rows: dividers between rows only', (tester) async {
        await pumpAction(
          tester,
          KezinListGroup(
            children: [
              for (var i = 0; i < count; i++)
                KezinSettingsRow(
                  title: 'Строка $i',
                  leadingIcon: KezinIcons.person,
                  onTap: () {},
                ),
            ],
          ),
          layout: _stretched,
        );
        final dividers = find.descendant(
          of: find.byType(KezinListGroup),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ColoredBox &&
                widget.color == _scheme(tester).outlineVariant,
          ),
        );
        expect(dividers, findsNWidgets(count - 1));
        expect(
          tester.getSize(find.byType(KezinListGroup)).height,
          56 * count + (count - 1),
        );
        if (count > 1) {
          final divider = tester.getRect(dividers.first);
          expect(divider.left, 16 + 28 + 12);
          expect(divider.right, 440 - 16);
          expect(divider.height, 1);
        }
      });
    }

    testWidgets('divider without leading starts at 16; corners clipped', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const KezinListGroup(
          header: 'Настройки',
          footer: 'Пояснение',
          children: [
            KezinSettingsRow(title: 'Один'),
            KezinSettingsRow(title: 'Два'),
          ],
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      final divider = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == scheme.outlineVariant,
        ),
      );
      expect(divider.left, 16);
      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clip.borderRadius, KezinShape.radiusLarge);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              widget.color == scheme.surfaceContainerLow,
        ),
        findsOneWidget,
      );
      final rows = tester.getRect(find.byType(ClipRRect));
      expect(rows.top - tester.getRect(find.text('Настройки')).bottom, 8);
      expect(tester.getRect(find.text('Пояснение')).top - rows.bottom, 8);
      expect(tester.getRect(find.text('Настройки')).left, 16);
    });
  });

  group('KezinListView', () {
    testWidgets('16 insets, 24 between groups, hugging', (tester) async {
      await pumpAction(
        tester,
        const KezinListView(
          groups: [
            KezinListGroup(children: [KezinSettingsRow(title: 'Один')]),
            KezinListGroup(children: [KezinSettingsRow(title: 'Два')]),
          ],
        ),
        layout: (child) => SingleChildScrollView(child: child),
      );
      final groups = find.byType(KezinListGroup);
      final first = tester.getRect(groups.first);
      final second = tester.getRect(groups.last);
      expect(first.topLeft, const Offset(16, 16));
      expect(first.width, 440 - 32);
      expect(second.top - first.bottom, 24);
      expect(
        tester.getSize(find.byType(KezinListView)).height,
        16 + 56 + 24 + 56 + 16,
      );
    });
  });

  group('KezinListFooter', () {
    testWidgets('load more and retry call back; loading and end are text', (
      tester,
    ) async {
      var loads = 0;
      var retries = 0;
      await pumpAction(
        tester,
        KezinListFooter.loadMore(
          label: 'Показать ещё',
          onPressed: () => loads++,
        ),
        layout: _stretched,
      );
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton)).type,
        KezinButtonType.outlined,
      );
      await tester.tap(find.text('Показать ещё'));
      expect(loads, 1);
      expect(tester.getSize(find.byType(KezinListFooter)).height, 16 + 48 + 16);

      await pumpAction(
        tester,
        KezinListFooter.error(
          message: 'Не удалось загрузить',
          retryLabel: 'Попробовать снова',
          onRetry: () => retries++,
        ),
        layout: _stretched,
      );
      final scheme = _scheme(tester);
      expect(
        tester.widget<Text>(find.text('Не удалось загрузить')).style?.color,
        scheme.error,
      );
      await tester.tap(find.text('Попробовать снова'));
      expect(retries, 1);
      final message = tester.getRect(find.text('Не удалось загрузить'));
      expect(tester.getRect(find.byType(KezinButton)).top - message.bottom, 12);

      await pumpAction(
        tester,
        const KezinListFooter.loading(text: 'Загружаем ещё…'),
        layout: _stretched,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Загружаем ещё…'), findsOneWidget);

      await pumpAction(
        tester,
        const KezinListFooter.end(text: 'Ты посмотрел все встречи'),
        layout: _stretched,
      );
      expect(find.byType(KezinButton), findsNothing);
      expect(tester.getSize(find.byType(KezinListFooter)).height, 16 + 20 + 16);
    });
  });
}
