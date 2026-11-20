import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/package_assets.dart';
import '../support/shell_harness.dart';

void main() {
  usePackageAssets();

  final theme = KezinTheme.light();
  const tagline = 'Less scrolling. More living.';
  const copyright = '© 2026 Kezin · Алматы';

  final opened = <String>[];

  List<KezinFooterLink> links(List<String> labels) => [
    for (final label in labels)
      KezinFooterLink(label: label, onPressed: () => opened.add(label)),
  ];

  const three = ['О проекте', 'Правила сообщества', 'Поддержка'];
  const five = [
    ...three,
    'Пользовательское соглашение',
    'Политика конфиденциальности',
  ];

  Future<void> pumpFooter(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    textScale: textScale,
    child: Align(alignment: Alignment.bottomCenter, child: child),
  );

  testWidgets('desktop: padding 32, wordmark and tagline, links, copyright', (
    tester,
  ) async {
    opened.clear();
    await pumpFooter(
      tester,
      KezinDesktopFooter(
        tagline: tagline,
        links: links(three),
        copyright: copyright,
      ),
      size: const Size(1280, 900),
    );
    final footer = find.byType(KezinDesktopFooter);
    expect(tester.getSize(footer).width, 1280);
    final top = tester.getTopLeft(footer);
    expect(tester.getTopLeft(find.text('kezin')) - top, const Offset(32, 32));
    expect(
      tester.widget<Text>(find.text('kezin')).style?.fontSize,
      theme.textTheme.headlineMedium?.fontSize,
    );
    final taglineText = tester.widget<Text>(find.text(tagline));
    expect(taglineText.style?.fontSize, theme.textTheme.titleLarge?.fontSize);
    expect(taglineText.style?.color, theme.colorScheme.onSurface);
    expect(
      tester.getTopLeft(find.text(tagline)).dx,
      tester.getTopRight(find.text('kezin')).dx + 16,
    );
    final copyrightText = tester.widget<Text>(find.text(copyright));
    expect(copyrightText.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    expect(copyrightText.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(find.byType(KezinLink), findsNWidgets(3));
    expect(find.text('·'), findsNWidgets(2));
    expect(
      tester.getBottomLeft(find.text(copyright)).dy,
      tester.getBottomLeft(footer).dy - 32,
    );
    final fill = tester.widget<ColoredBox>(
      find.descendant(of: footer, matching: find.byType(ColoredBox)).first,
    );
    expect(fill.color, theme.colorScheme.surface);
    await tester.tap(find.text('Поддержка'));
    expect(opened, ['Поддержка']);
  });

  testWidgets('desktop: unbounded width is the Figma 1280', (tester) async {
    await pumpShell(
      tester,
      size: const Size(1440, 900),
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: KezinDesktopFooter(),
      ),
    );
    expect(tester.getSize(find.byType(KezinDesktopFooter)).width, 1280);
  });

  testWidgets('only the wordmark without tagline, links and copyright', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const KezinDesktopFooter(),
      size: const Size(1280, 900),
    );
    expect(find.byType(KezinLink), findsNothing);
    expect(find.byType(Text), findsOneWidget);
    // Wordmark (headline/medium, 36 high) plus padding 32 on both sides.
    expect(tester.getSize(find.byType(KezinDesktopFooter)).height, 100);
  });

  testWidgets('mobile: padding 16, tagline wraps, links wrap to lines', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      KezinMobileFooter(
        tagline: tagline,
        links: links(five),
        copyright: copyright,
      ),
      size: const Size(440, 900),
    );
    final footer = find.byType(KezinMobileFooter);
    expect(tester.getSize(footer).width, 440);
    expect(
      tester.getTopLeft(find.text('kezin')).dx - tester.getTopLeft(footer).dx,
      16,
    );
    // Wordmark centred against the wrapped tagline, which starts at 16.
    expect(
      tester.getTopLeft(find.text(tagline)).dy - tester.getTopLeft(footer).dy,
      16,
    );
    expect(
      tester.getCenter(find.text('kezin')).dy,
      tester.getCenter(find.text(tagline)).dy,
    );
    expect(tester.getSize(find.text(tagline)).height, greaterThan(28));
    expect(
      tester.getTopLeft(find.text(five.last)).dy,
      greaterThan(tester.getTopLeft(find.text(five.first)).dy),
    );
    for (final label in five) {
      expect(tester.getTopRight(find.text(label)).dx, lessThan(440 - 16));
    }
  });

  testWidgets('mobile: unbounded width is the Figma 440', (tester) async {
    await pumpShell(
      tester,
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: KezinMobileFooter(),
      ),
    );
    expect(tester.getSize(find.byType(KezinMobileFooter)).width, 440);
  });

  testWidgets('mobile: 320 at text scale 2, no overflow', (tester) async {
    await pumpShell(
      tester,
      size: const Size(320, 900),
      textScale: 2,
      child: SingleChildScrollView(
        child: KezinMobileFooter(
          tagline: tagline,
          links: links(five),
          copyright: copyright,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('semantics: contentInfo, links, separators hidden', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpFooter(
      tester,
      KezinDesktopFooter(links: links(three), copyright: copyright),
      size: const Size(1280, 900),
    );
    final region = tester.getSemantics(
      find.descendant(
        of: find.byType(KezinDesktopFooter),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.role == SemanticsRole.contentInfo,
        ),
      ),
    );
    expect(region.role, SemanticsRole.contentInfo);
    expect(
      tester.getSemantics(find.text('Поддержка')),
      isSemantics(label: 'Поддержка', isLink: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('·'), findsNothing);
    handle.dispose();
  });

  testWidgets('a separator stays on the line of the link after it', (
    tester,
  ) async {
    for (final width in [440.0, 360.0, 320.0]) {
      await pumpShell(
        tester,
        size: Size(width, 900),
        child: SingleChildScrollView(
          child: KezinMobileFooter(links: links(five)),
        ),
      );
      final separators = find.text('·');
      expect(separators, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        expect(
          tester.getCenter(separators.at(i)).dy,
          tester.getCenter(find.text(five[i + 1])).dy,
          reason: '$width ${five[i + 1]}',
        );
        expect(
          tester.getTopLeft(separators.at(i)).dx,
          lessThan(tester.getTopLeft(find.text(five[i + 1])).dx),
        );
      }
      final wrap = tester.widget<Wrap>(find.byType(Wrap));
      expect(wrap.runSpacing, KezinSpacing.spacing4);
    }
  });

  testWidgets('desktop wide window: Surface full width, content in 1280', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const KezinDesktopFooter(tagline: tagline),
      size: const Size(1600, 900),
    );
    final footer = find.byType(KezinDesktopFooter);
    expect(tester.getSize(footer).width, 1600);
    expect(tester.getTopLeft(find.text('kezin')).dx, (1600 - 1280) / 2 + 32);
    expect(
      tester.getTopRight(find.text(tagline)).dx,
      lessThanOrEqualTo(1600 - (1600 - 1280) / 2 - 32),
    );
  });

  testWidgets('mobile wide window: the content fills the width', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const KezinMobileFooter(copyright: copyright),
      size: const Size(900, 900),
    );
    expect(tester.getTopLeft(find.text('kezin')).dx, 16);
  });

  testWidgets('narrower than the padding: no negative constraints', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const KezinMobileFooter(),
      size: const Size(24, 900),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty tagline and copyright are hidden like null', (
    tester,
  ) async {
    await pumpFooter(
      tester,
      const KezinDesktopFooter(tagline: '', copyright: ''),
      size: const Size(1280, 900),
    );
    expect(find.byType(Text), findsOneWidget);
    expect(tester.getSize(find.byType(KezinDesktopFooter)).height, 100);
  });

  testWidgets('a link without onPressed is disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpFooter(
      tester,
      const KezinDesktopFooter(
        links: [KezinFooterLink(label: 'Поддержка', onPressed: null)],
      ),
      size: const Size(1280, 900),
    );
    expect(
      tester.widget<KezinLink>(find.byType(KezinLink)).onPressed,
      isNull,
    );
    expect(
      tester.getSemantics(find.text('Поддержка')),
      isSemantics(
        label: 'Поддержка',
        isLink: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });
}
