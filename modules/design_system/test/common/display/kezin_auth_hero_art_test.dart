import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/display/internal/kezin_auth_hero_color_mapper.dart';
import 'package:design_system/src/foundation/tokens/kezin_auth_hero_colors.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  test('every colour of the SVG is in the role table', () {
    final svg = packageFile(Assets.media.authHero.path).readAsStringSync();
    final colours =
        RegExp('(?:fill|stroke)="([^"]*)"')
            .allMatches(svg)
            .map((match) => match.group(1) ?? '')
            .toSet()
          ..remove('none');
    expect(colours, hasLength(KezinAuthHeroColors.roles.length));
    for (final value in colours) {
      expect(value, matches(RegExp(r'^#[0-9A-F]{6}$')));
      final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
      expect(KezinAuthHeroColors.roles, contains(argb), reason: value);
    }
  });

  test('the colour mapper swaps a role colour and keeps the alpha', () {
    const mapper = KezinAuthHeroColorMapper({
      KezinAuthHeroRole.brand: Color(0xFF00FF00),
    });
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0x125726D2)),
      const Color(0xFF00FF00).withValues(alpha: 0x12 / 0xFF),
    );
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFF1D1D1D)),
      const Color(0xFF1D1D1D),
    );
    expect(
      mapper,
      const KezinAuthHeroColorMapper({
        KezinAuthHeroRole.brand: Color(0xFF00FF00),
      }),
    );
    expect(
      mapper.hashCode,
      const KezinAuthHeroColorMapper({
        KezinAuthHeroRole.brand: Color(0xFF00FF00),
      }).hashCode,
    );
  });

  for (final (name, theme) in [
    ('light', KezinTheme.light()),
    ('dark', KezinTheme.dark()),
  ]) {
    testWidgets('maps every role to the $name theme, decorative', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Center(
            child: SizedBox(width: 196, child: KezinAuthHeroArt()),
          ),
        ),
      );
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      final loader = picture.bytesLoader as SvgAssetLoader;
      final mapper = loader.colorMapper as KezinAuthHeroColorMapper?;
      final scheme = theme.colorScheme;
      expect(mapper?.colors, {
        KezinAuthHeroRole.brand: theme.extension<KezinBrandColors>()?.brand,
        KezinAuthHeroRole.tertiaryContainer: scheme.tertiaryContainer,
        KezinAuthHeroRole.onSurface: scheme.onSurface,
        KezinAuthHeroRole.surface: scheme.surface,
        KezinAuthHeroRole.onPrimary: scheme.onPrimary,
      });
      expect(picture.excludeFromSemantics, isTrue);
      expect(loader.packageName, Assets.package);
      handle.dispose();
    });
  }

  testWidgets('keeps 392 : 340 in a bounded width; unbounded is 392 × 340', (
    tester,
  ) async {
    final art = find.byType(KezinAuthHeroArt);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        home: const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 196, child: KezinAuthHeroArt()),
        ),
      ),
    );
    expect(tester.getSize(art).width, 196);
    expect(tester.getSize(art).height, closeTo(170, 0.01));
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        home: const Align(
          alignment: Alignment.topLeft,
          child: UnconstrainedBox(child: KezinAuthHeroArt()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(art).width, KezinSize.authHero.width);
    expect(tester.getSize(art).height, KezinSize.authHero.height);
  });

  testWidgets('dark theme paints its own role colours', (tester) async {
    final boundaryKey = GlobalKey();
    final theme = KezinTheme.dark();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundaryKey,
            child: const SizedBox(width: 392, child: KezinAuthHeroArt()),
          ),
        ),
      ),
    );
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    await tester.runAsync(
      () => (picture.bytesLoader as SvgAssetLoader).loadBytes(null),
    );
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data;
    });
    if (bytes == null) fail('the art was not rasterized');
    final colours = {
      for (var i = 0; i < bytes.lengthInBytes; i += 4)
        if (bytes.getUint8(i + 3) == 0xFF) bytes.getUint32(i) >> 8,
    };
    int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
    final scheme = theme.colorScheme;
    expect(colours, contains(rgb(scheme.onSurface)));
    expect(colours, contains(rgb(scheme.tertiaryContainer)));
    // The light `Tertiary Container` of the file is gone.
    expect(colours, isNot(contains(0xFFB84D)));
  });
}
