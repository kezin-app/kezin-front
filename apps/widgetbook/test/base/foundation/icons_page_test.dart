import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/base/foundation/icons_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/pump_page.dart';

void main() {
  usePackageAssets();

  ColorFilter? filterOf(WidgetTester tester, String figmaName) => tester
      .widget<SvgPicture>(
        find.descendant(
          of: tileOf(figmaName),
          matching: find.byType(SvgPicture),
        ),
      )
      .colorFilter;

  testWidgets('shows one tile per KezinIcons value with its Figma name', (
    tester,
  ) async {
    await pumpPage(tester, const IconsPage(), KezinTheme.light());

    expect(
      find.byType(TokenTile, skipOffstage: false),
      findsNWidgets(KezinIcons.values.length),
    );
    expect(
      [
        for (final tile in tester.widgetList<TokenTile>(
          find.byType(TokenTile, skipOffstage: false),
        ))
          tile.figmaName,
      ],
      [for (final icon in KezinIcons.values) icon.figmaName],
    );
    expectToken('Shared/Icon/Add', 'KezinIcons.add');
    expectToken('Shared/Icon/Arrow Back', 'KezinIcons.arrowBack');
    expectToken('Shared/Icon/Feed/Outline', 'KezinIcons.feedOutline');

    final icon = tester.widget<KezinIcon>(
      find.descendant(
        of: tileOf('Shared/Icon/Arrow Back'),
        matching: find.byType(KezinIcon),
      ),
    );
    expect(icon.icon, KezinIcons.arrowBack);
    expect(tester.getSize(find.byWidget(icon)), const Size(24, 24));
  });

  testWidgets('the glyphs take the on-surface color of the theme', (
    tester,
  ) async {
    await pumpPage(tester, const IconsPage(), KezinTheme.light());
    expect(
      filterOf(tester, 'Shared/Icon/Add'),
      const ColorFilter.mode(Color(0xFF1D1D1D), BlendMode.srcIn),
    );

    await pumpPage(tester, const IconsPage(), KezinTheme.dark());
    await tester.pumpAndSettle();
    expect(
      filterOf(tester, 'Shared/Icon/Add'),
      const ColorFilter.mode(Color(0xFFE6E6E6), BlendMode.srcIn),
    );
  });

  testWidgets('a glyph loads from the design system package and paints', (
    tester,
  ) async {
    const icon = KezinIcons.bookmarkFilled;
    final boundaryKey = GlobalKey();
    await pumpPage(
      tester,
      RepaintBoundary(key: boundaryKey, child: const IconsPage()),
      KezinTheme.light(),
    );
    await tester.runAsync(
      () => SvgAssetLoader(
        icon.assetPath,
        packageName: KezinIcons.package,
      ).loadBytes(null),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final glyph = find.descendant(
      of: tileOf(icon.figmaName),
      matching: find.byType(KezinIcon),
    );
    await tester.ensureVisible(glyph);
    await tester.pumpAndSettle();
    final rect = tester.getRect(glyph);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      image.dispose();
      return (data, width);
    });
    final (data, width) = bytes ?? (null, 0);
    if (data == null) fail('the page was not rasterized');

    // Pixels of the glyph square painted in on-surface (#1D1D1D).
    var painted = 0;
    for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
      for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
        if (data.getUint32((y * width + x) * 4) == 0x1D1D1DFF) painted++;
      }
    }
    expect(painted, greaterThan(0), reason: 'the glyph did not paint');
  });
}
