import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/catalogue_tree.dart';
import 'package:kezin_widgetbook/src/product/mobile/shell/mobile_shell_folder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: MobileShellFolder.components,
    declared: MobileShellFolder.families,
    families: const {
      'BottomNavigation': KezinBottomNavigation,
      'MobileHeader': KezinMobileHeader,
      'MobileFooter': KezinMobileFooter,
    },
    path: path,
  );

  test('every mobile shell family has its Figma variants', () {
    final useCases = {
      for (final component in MobileShellFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['BottomNavigation'], MobileShellFolder.bottomVariants.keys);
    expect(useCases['MobileHeader'], MobileShellFolder.headerVariants.keys);
    expect(useCases['MobileFooter'], MobileShellFolder.footerVariants);
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: index)
        in MobileShellFolder.bottomVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('BottomNavigation', name)}');
      final bar = first<KezinBottomNavigation>(tester);
      expect(bar.selectedIndex, index, reason: name);
      expect(bar.createLabel, MobileShellFolder.createLabel, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: greeting)
        in MobileShellFolder.headerVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('MobileHeader', name)}');
      expect(
        first<KezinMobileHeader>(tester).greeting != null,
        greeting,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the bottom navigation selection reacts to taps', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('BottomNavigation', 'Feed')}');
    await tester.tap(find.text('Профиль'));
    await tester.pump();
    expect(first<KezinBottomNavigation>(tester).selectedIndex, 3);
  });
}
