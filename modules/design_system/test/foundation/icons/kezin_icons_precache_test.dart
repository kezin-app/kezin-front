import 'package:design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  setUp(svg.cache.clear);

  testWidgets('KezinIcon reuses the entry precache put in the svg cache', (
    tester,
  ) async {
    await tester.runAsync(
      () => KezinIcons.precache(const [KezinIcons.add, KezinIcons.bell]),
    );
    expect(svg.cache.count, 2);

    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        home: const Row(
          children: [KezinIcon(KezinIcons.add), KezinIcon(KezinIcons.bell)],
        ),
      ),
    );

    // A KezinIcon whose cache key differed from the precached one would add
    // a second entry for the same file.
    expect(svg.cache.count, 2);
  });
}
