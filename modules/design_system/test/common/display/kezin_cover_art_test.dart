import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/display/internal/kezin_cover_art_color_mapper.dart';
import 'package:design_system/src/foundation/tokens/kezin_cover_art_colors.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../actions/support/action_harness.dart';

void main() {
  usePackageAssets();

  final boundaryKey = GlobalKey();

  Future<void> pumpArt(
    WidgetTester tester, {
    ThemeData? theme,
    Size? size = const Size(440, 200),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? KezinTheme.light(),
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundaryKey,
            child: size == null
                ? const UnconstrainedBox(child: KezinCoverArt())
                : SizedBox.fromSize(size: size, child: const KezinCoverArt()),
          ),
        ),
      ),
    );
  }

  /// Waits until the asset is decoded and painted.
  Future<void> settle(WidgetTester tester) async {
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    await tester.runAsync(
      () => (picture.bytesLoader as SvgAssetLoader).loadBytes(null),
    );
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
  }

  /// The distinct opaque RGB colours of the pumped art.
  Future<Set<int>> paintedColors(WidgetTester tester) async {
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
    return {
      for (var i = 0; i < bytes.lengthInBytes; i += 4)
        if (bytes.getUint8(i + 3) == 0xFF) bytes.getUint32(i) >> 8,
    };
  }

  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  testWidgets('fills its box on Surface Container, decorative', (tester) async {
    await pumpArt(tester);
    expect(tester.getSize(find.byType(KezinCoverArt)), const Size(440, 200));
    final fill = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(KezinCoverArt),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(fill.color, KezinTheme.light().colorScheme.surfaceContainer);
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture.fit, BoxFit.cover);
    expect(picture.excludeFromSemantics, isTrue);
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.assetName, Assets.media.coverMountains.path);
    expect(loader.packageName, Assets.package);
  });

  testWidgets('unbounded constraints take the Figma frame size', (
    tester,
  ) async {
    await pumpArt(tester, size: null);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(KezinCoverArt)), KezinSize.coverArt);
  });

  testWidgets('the cover art asset is bundled', (tester) async {
    final bytes = await tester.runAsync(
      () => rootBundle.load(
        'packages/${Assets.package}/${Assets.media.coverMountains.path}',
      ),
    );
    expect(bytes?.lengthInBytes, greaterThan(0));
  });

  test('every colour of the SVG is in the role table', () {
    final svg = packageFile(Assets.media.coverMountains.path)
        .readAsStringSync();
    final colours =
        RegExp('(?:fill|stroke)="([^"]*)"')
            .allMatches(svg)
            .map((match) => match.group(1) ?? '')
            .toSet()
          ..remove('none');
    expect(colours, isNotEmpty);
    for (final value in colours) {
      expect(value, matches(RegExp(r'^#[0-9A-F]{6}$')));
      final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
      expect(KezinCoverArtColors.roles, contains(argb), reason: value);
    }
  });

  test('the colour mapper swaps a role colour and keeps the alpha', () {
    const mapper = KezinCoverArtColorMapper({
      KezinCoverArtRole.outlineVariant: Color(0xFF00FF00),
    });
    expect(
      mapper.substitute(null, 'path', 'stroke', const Color(0xFFC8C8C8)),
      const Color(0xFF00FF00),
    );
    expect(
      mapper.substitute(null, 'path', 'stroke', const Color(0x80C8C8C8)),
      const Color(0xFF00FF00).withValues(alpha: 0x80 / 0xFF),
    );
    // A colour without a role, or a role without a colour, stays.
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFF123456)),
      const Color(0xFF123456),
    );
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFF5726D2)),
      const Color(0xFF5726D2),
    );
    expect(
      mapper,
      const KezinCoverArtColorMapper({
        KezinCoverArtRole.outlineVariant: Color(0xFF00FF00),
      }),
    );
    expect(
      mapper.hashCode,
      const KezinCoverArtColorMapper({
        KezinCoverArtRole.outlineVariant: Color(0xFF00FF00),
      }).hashCode,
    );
    expect(
      mapper,
      isNot(
        const KezinCoverArtColorMapper({
          KezinCoverArtRole.brand: Color(0xFF00FF00),
        }),
      ),
    );
  });

  for (final (name, theme) in [
    ('light', KezinTheme.light()),
    ('dark', KezinTheme.dark()),
  ]) {
    testWidgets('colours follow the $name theme', (tester) async {
      await pumpArt(tester, theme: theme);
      await settle(tester);
      final scheme = theme.colorScheme;
      final brand = theme.extension<KezinBrandColors>()?.brand;
      final colors = await paintedColors(tester);
      expect(colors, contains(rgb(scheme.surfaceContainer)));
      expect(colors, contains(rgb(scheme.outlineVariant)));
      if (brand != null) expect(colors, contains(rgb(brand)));
      if (theme.brightness == Brightness.dark) {
        expect(colors, isNot(contains(0xC8C8C8)));
      }
    });
  }

  testWidgets('KezinPressable: custom shape and padding', (tester) async {
    var taps = 0;
    await pumpAction(
      tester,
      KezinPressable(
        onPressed: () => taps++,
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
        child: const SizedBox.square(dimension: 88),
      ),
    );
    final frame = frameOf(tester);
    expect(frame.shape, const CircleBorder());
    expect(frame.padding, EdgeInsets.zero);
    expect(visualSize(tester), const Size(88, 88));
    await tester.tap(find.byType(KezinPressable));
    expect(taps, 1);
  });
}
