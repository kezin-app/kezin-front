import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';
import '../common/location_picker_cases.dart';

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;

  locationPickerCases(desktop: true);

  testWidgets('desktop: Surface, Corner/Extra-large, the error under '
      'the search; unbounded 960', (
    tester,
  ) async {
    await pumpProduct(tester, samplePicker(desktop: true), width: 960);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(KezinDesktopLocationPicker),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, scheme.surface);
    expect(material.shape, KezinShape.shapeExtraLarge);
    await pumpProduct(
      tester,
      samplePicker(desktop: true, status: KezinLocationPickerStatus.error),
      width: 960,
    );
    final field = tester.getRect(find.byType(KezinCombobox<String>));
    final error = tester.getRect(find.byType(KezinStateView));
    expect(error.top, closeTo(field.bottom + 24, 1));
    await pumpProduct(tester, samplePicker(desktop: true), width: null);
    expect(tester.getSize(find.byType(KezinDesktopLocationPicker)).width, 960);
  });

  productGoldens(
    'desktop_location_picker',
    () => samplePicker(desktop: true),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_selected',
    () =>
        samplePicker(desktop: true, status: KezinLocationPickerStatus.selected),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_error',
    () => samplePicker(desktop: true, status: KezinLocationPickerStatus.error),
    width: 960,
  );
}
