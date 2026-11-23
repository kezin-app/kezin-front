import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

void main() {
  usePackageAssets();
  final art = find.byType(KezinAuthHeroArt);

  testWidgets('fills up to 392 at 392 : 340, centred', (tester) async {
    await pumpProduct(tester, const KezinAuthHero(), width: 320);
    expect(tester.getSize(art).width, 320);
    expect(tester.getSize(art).height, closeTo(320 * 340 / 392, 0.01));
    await pumpProduct(tester, const KezinAuthHero(), width: 560);
    expect(tester.getSize(art).width, closeTo(KezinSize.authHero.width, 0.01));
    expect(
      tester.getSize(art).height,
      closeTo(KezinSize.authHero.height, 0.01),
    );
    expect(
      tester.getCenter(art).dx,
      tester.getCenter(find.byType(KezinAuthHero)).dx,
    );
  });

  testWidgets('decorative: nothing announced', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, const KezinAuthHero());
    expect(
      tester.getSemantics(find.byType(KezinAuthHero)).label,
      isEmpty,
    );
    handle.dispose();
  });

  productGoldens('auth_hero', () => const KezinAuthHero(), width: 392);
}
