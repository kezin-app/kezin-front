import 'dart:convert';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

/// A valid 1 × 1 PNG.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).kezinColors;

/// Fill colours of the [ColoredBox]es under [of].
List<Color> _fills(WidgetTester tester, Finder of) => tester
    .widgetList<ColoredBox>(
      find.descendant(of: of, matching: find.byType(ColoredBox)),
    )
    .map((box) => box.color)
    .toList();

void main() {
  group('KezinAvatar', () {
    test('initials come from the first graphemes of the name', () {
      expect(KezinAvatar.initialsOf('Бакберди Есентай'), 'БЕ');
      expect(KezinAvatar.initialsOf('  айгерим  '), 'АЙ');
      expect(KezinAvatar.initialsOf('Ан Ли Ко'), 'АЛ');
      expect(KezinAvatar.initialsOf(''), '');
      expect(KezinAvatar.initialsOf(null), '');
    });

    for (final (size, dimension) in [
      (KezinAvatarSize.small, 32.0),
      (KezinAvatarSize.medium, 40.0),
      (KezinAvatarSize.large, 56.0),
      (KezinAvatarSize.extraLarge, 80.0),
    ]) {
      testWidgets('${size.name} is a $dimension circle for every content', (
        tester,
      ) async {
        for (final avatar in [
          KezinAvatar(size: size, name: 'Бакберди Есентай'),
          KezinAvatar(size: size),
          KezinAvatar(size: size, image: MemoryImage(_pixel), name: 'Б Е'),
        ]) {
          await pumpAction(tester, avatar, textScale: 2);
          expect(
            tester.getSize(find.byType(KezinAvatar)),
            Size.square(dimension),
          );
          expect(find.byType(ClipOval), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('initials on Primary Container, placeholder otherwise', (
      tester,
    ) async {
      await pumpAction(tester, const KezinAvatar(name: 'Бакберди Есентай'));
      expect(find.text('БЕ'), findsOneWidget);
      expect(
        _fills(tester, find.byType(KezinAvatar)),
        contains(_scheme(tester).primaryContainer),
      );
      expect(find.byType(KezinIcon), findsNothing);

      await pumpAction(tester, const KezinAvatar(name: '   '));
      final icon = tester.widget<KezinIcon>(find.byType(KezinIcon));
      expect(icon.icon, KezinIcons.person);
      expect(icon.size, KezinSize.avatarIconMedium);
      expect(
        _fills(tester, find.byType(KezinAvatar)),
        contains(_scheme(tester).surfaceContainerHighest),
      );
    });

    testWidgets('an image that fails falls back to the initials', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinAvatar(
          image: MemoryImage(Uint8List.fromList([0, 1, 2, 3])),
          name: 'Бакберди Есентай',
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Durations.short4));
      await tester.pump();
      expect(find.text('БЕ'), findsOneWidget);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a loaded image covers the initials', (tester) async {
      final image = MemoryImage(_pixel);
      await pumpAction(tester, KezinAvatar(image: image, name: 'Б Е'));
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(KezinAvatar))),
      );
      await tester.pump();
      expect(find.byType(RawImage), findsOneWidget);
      final avatar = tester.getRect(find.byType(KezinAvatar));
      expect(tester.getRect(find.byType(RawImage)), avatar);
    });

    testWidgets('border, badge at the edge and loading cover', (tester) async {
      await pumpAction(
        tester,
        const KezinAvatar(
          size: KezinAvatarSize.large,
          name: 'Б Е',
          showBorder: true,
          badge: KezinBadge.dot(),
          loading: true,
        ),
      );
      final scheme = _scheme(tester);
      final avatar = tester.getRect(find.byType(ClipOval));
      expect(avatar.size, const Size.square(56));

      final slot = tester.getRect(
        find
            .ancestor(
              of: find.byType(KezinBadge),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(slot.size, const Size.square(KezinSize.avatarBadgeSlotLarge));
      expect(slot.bottomRight, avatar.bottomRight);
      expect(
        tester.getSize(find.byType(KezinBadge)),
        const Size.square(KezinSize.badgeDotMedium),
      );

      final border = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ClipOval),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .map((decoration) => decoration.shape)
          .whereType<CircleBorder>()
          .single;
      expect(border.side.color, scheme.outlineVariant);
      expect(border.side.width, KezinSize.strokeDefault);
      expect(border.side.strokeAlign, BorderSide.strokeAlignInside);

      expect(
        _fills(tester, find.byType(ClipOval)),
        contains(scheme.surfaceContainerHigh),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('the badge slot moves to the start edge in RTL', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: KezinAvatar(name: 'Б Е', badge: KezinBadge.dot()),
        ),
      );
      final avatar = tester.getRect(find.byType(ClipOval));
      final badge = tester.getCenter(find.byType(KezinBadge));
      expect(badge.dx, lessThan(avatar.center.dx));
    });

    testWidgets('is an image named by alt, else by the name', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinAvatar(name: 'Бакберди Есентай', alt: 'Фото профиля'),
      );
      expect(
        tester.getSemantics(find.byType(KezinAvatar)),
        matchesSemantics(label: 'Фото профиля', isImage: true),
      );
      await pumpAction(tester, const KezinAvatar(name: 'Бакберди Есентай'));
      expect(
        tester.getSemantics(find.byType(KezinAvatar)),
        matchesSemantics(label: 'Бакберди Есентай', isImage: true),
      );
      await pumpAction(
        tester,
        const KezinAvatar(name: 'Б Е', excludeFromSemantics: true),
      );
      expect(find.bySemanticsLabel('Б Е'), findsNothing);
      handle.dispose();
    });
  });

  group('KezinAvatarStack', () {
    List<KezinAvatar> people(int count) => [
      for (var i = 0; i < count; i++)
        KezinAvatar(
          size: KezinAvatarSize.small,
          name: 'Имя $i',
          showBorder: true,
        ),
    ];

    for (final (visible, count) in [
      (KezinAvatarStackVisible.three, 3),
      (KezinAvatarStackVisible.five, 5),
    ]) {
      testWidgets('${visible.name} overlaps $count avatars by 8', (
        tester,
      ) async {
        await pumpAction(
          tester,
          KezinAvatarStack(avatars: people(7), visible: visible),
        );
        expect(find.byType(KezinAvatar), findsNWidgets(count));
        final rects = tester
            .widgetList<KezinAvatar>(find.byType(KezinAvatar))
            .map((avatar) => tester.getRect(find.byWidget(avatar)))
            .toList();
        for (var i = 1; i < rects.length; i++) {
          expect(rects[i].left - rects[i - 1].right, -8);
        }
        expect(rects.last.right - rects.first.left, 32 + 24 * (count - 1));
      });
    }

    testWidgets('fewer people show only those; overflow is text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinAvatarStack(
          avatars: people(2),
          visible: KezinAvatarStackVisible.five,
          overflow: '+3',
          semanticLabel: 'Имя 0, Имя 1 и ещё 3',
        ),
      );
      expect(find.byType(KezinAvatar), findsNWidgets(2));
      expect(find.text('+3'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(KezinAvatarStack)),
        matchesSemantics(label: 'Имя 0, Имя 1 и ещё 3', isImage: true),
      );
      handle.dispose();
    });
  });

  group('KezinBadge', () {
    for (final (size, dot, count) in [
      (KezinBadgeSize.small, 6.0, 16.0),
      (KezinBadgeSize.medium, 8.0, 24.0),
    ]) {
      testWidgets('${size.name}: dot $dot, count at least $count', (
        tester,
      ) async {
        for (final tone in KezinBadgeTone.values) {
          await pumpAction(tester, KezinBadge.dot(size: size, tone: tone));
          expect(tester.getSize(find.byType(KezinBadge)), Size.square(dot));
          await pumpAction(tester, KezinBadge.count(3, size: size, tone: tone));
          // The test font draws digits as wide as their size; Roboto fits
          // one digit in the minimum.
          final one = tester.getSize(find.byType(KezinBadge));
          expect(one.height, count);
          expect(one.width, greaterThanOrEqualTo(count));
          await pumpAction(
            tester,
            KezinBadge.count(1000, size: size, tone: tone),
          );
          final wide = tester.getSize(find.byType(KezinBadge));
          expect(wide.height, count);
          expect(wide.width, greaterThan(count));
          expect(find.text('99+'), findsOneWidget);
        }
      });
    }

    testWidgets('tones use the Figma roles', (tester) async {
      Future<(Color?, Color?)> paint(KezinBadge badge) async {
        await pumpAction(tester, badge);
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(KezinBadge),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as ShapeDecoration;
        final text = find.descendant(
          of: find.byType(KezinBadge),
          matching: find.byType(Text),
        );
        return (
          decoration.color,
          text.evaluate().isEmpty
              ? null
              : tester.widget<Text>(text).style?.color,
        );
      }

      await pumpAction(tester, const SizedBox());
      final scheme = _scheme(tester);
      expect(await paint(const KezinBadge.dot(tone: KezinBadgeTone.neutral)), (
        scheme.onSurfaceVariant,
        null,
      ));
      expect(await paint(const KezinBadge.dot()), (scheme.primary, null));
      expect(await paint(const KezinBadge.dot(tone: KezinBadgeTone.error)), (
        scheme.error,
        null,
      ));
      expect(await paint(const KezinBadge.count(2)), (
        scheme.error,
        scheme.onError,
      ));
      expect(
        await paint(const KezinBadge.count(2, tone: KezinBadgeTone.brand)),
        (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      );
      expect(
        await paint(const KezinBadge.count(2, tone: KezinBadgeTone.neutral)),
        (scheme.surfaceContainerHighest, scheme.onSurface),
      );
    });

    testWidgets('a count of 0 or less hides the badge', (tester) async {
      for (final count in [0, -4]) {
        await pumpAction(tester, KezinBadge.count(count));
        expect(tester.getSize(find.byType(KezinBadge)), Size.zero);
        expect(find.byType(Text), findsNothing);
      }
    });

    testWidgets('adds its count or meaning to the parent label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const MergeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Сообщения'),
              KezinBadge.count(123, semanticLabel: '123 непрочитанных'),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(Row)),
        matchesSemantics(label: 'Сообщения\n123 непрочитанных'),
      );
      await pumpAction(tester, const KezinBadge.count(5));
      expect(find.bySemanticsLabel('5'), findsOneWidget);
      await pumpAction(tester, const KezinBadge.dot());
      expect(
        tester.getSemantics(find.byType(KezinBadge)).label,
        isEmpty,
      );
      handle.dispose();
    });
  });

  group('KezinStatusLabel', () {
    testWidgets('layout: min 32, padding 8, gap 8, icon 16, Corner 8', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const KezinStatusLabel(label: 'Ожидает', icon: KezinIcons.info),
      );
      final label = tester.getRect(find.byType(KezinStatusLabel));
      final icon = tester.getRect(find.byType(KezinIcon));
      final text = tester.getRect(find.text('Ожидает'));
      expect(label.height, greaterThanOrEqualTo(32));
      expect(icon.size, const Size.square(16));
      expect(icon.left - label.left, 8);
      expect(text.left - icon.right, 8);
      expect(label.right - text.right, 8);
      final shape =
          (tester
                          .widget<DecoratedBox>(
                            find.descendant(
                              of: find.byType(KezinStatusLabel),
                              matching: find.byType(DecoratedBox),
                            ),
                          )
                          .decoration
                      as ShapeDecoration)
                  .shape
              as RoundedRectangleBorder;
      expect(shape.borderRadius, KezinShape.radiusSmall);
    });

    testWidgets('the desktop theme drops the strokes and keeps the fills', (
      tester,
    ) async {
      ShapeDecoration decoration() =>
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(KezinStatusLabel),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as ShapeDecoration;
      for (final tone in KezinStatusTone.values) {
        final label = KezinStatusLabel(label: 'Статус', tone: tone);
        await pumpAction(tester, label);
        final fill = decoration().color;
        await pumpAction(
          tester,
          KezinDesktopTheme(child: label),
        );
        expect(decoration().color, fill, reason: tone.name);
        expect(
          (decoration().shape as RoundedRectangleBorder).side,
          BorderSide.none,
          reason: tone.name,
        );
      }
    });

    testWidgets('each tone uses its tonal container and stroke', (
      tester,
    ) async {
      await pumpAction(tester, const SizedBox());
      final scheme = _scheme(tester);
      final brand = tester.element(find.byType(Material).first).kezinBrand;
      final expected = {
        KezinStatusTone.neutral: (
          scheme.surfaceContainerHigh,
          null,
          scheme.onSurface,
        ),
        KezinStatusTone.info: (
          scheme.secondaryContainer,
          brand.brand,
          scheme.onSecondaryContainer,
        ),
        KezinStatusTone.success: (
          scheme.surfaceContainerHighest,
          scheme.primary,
          scheme.onSurface,
        ),
        KezinStatusTone.warning: (
          scheme.tertiaryContainer,
          null,
          scheme.onTertiaryContainer,
        ),
        KezinStatusTone.error: (
          scheme.errorContainer,
          null,
          scheme.onErrorContainer,
        ),
      };
      for (final MapEntry(key: tone, value: (fill, stroke, content))
          in expected.entries) {
        await pumpAction(tester, KezinStatusLabel(label: 'Статус', tone: tone));
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(KezinStatusLabel),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as ShapeDecoration;
        expect(decoration.color, fill, reason: tone.name);
        final side = (decoration.shape as RoundedRectangleBorder).side;
        expect(
          side == BorderSide.none ? null : side.color,
          stroke,
          reason: tone.name,
        );
        expect(
          tester.widget<Text>(find.text('Статус')).style?.color,
          content,
          reason: tone.name,
        );
      }
    });

    testWidgets('hugs; a long label ellipsizes in a bounded width', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const KezinStatusLabel(label: 'Активен'),
        layout: (child) => Align(alignment: Alignment.topLeft, child: child),
      );
      expect(
        tester.getSize(find.byType(KezinStatusLabel)).width,
        lessThan(200),
      );

      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          const KezinStatusLabel(label: longLabel, icon: KezinIcons.warning),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        expect(isEllipsized(tester, longLabel), isTrue);
        expect(
          tester.getSize(find.byType(KezinStatusLabel)).width,
          lessThanOrEqualTo(width),
        );
      }
    });

    testWidgets('is read as its label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinStatusLabel(label: 'Заблокирован', icon: KezinIcons.warning),
      );
      expect(find.bySemanticsLabel('Заблокирован'), findsOneWidget);
      handle.dispose();
    });
  });
}
