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

  testWidgets('desktop: Surface, Corner/Extra-large, search column beside '
      'the map from 664 of content; stacks below; unbounded 960', (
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
    final field = tester.getRect(find.byType(KezinCombobox<String>));
    final map = tester.getRect(find.byType(KezinMapPreview));
    expect(field.width, KezinSize.locationPickerSearchWidth);
    expect(map.left, closeTo(field.right + 24, 1));
    expect(map.top, closeTo(field.top, 1));
    // 664 of content (712 with the padding): the map is as wide as the
    // search column.
    await pumpProduct(tester, samplePicker(desktop: true), width: 712);
    expect(
      tester.getSize(find.byType(KezinMapPreview)).width,
      KezinSize.locationPickerSearchWidth,
    );
    await pumpProduct(tester, samplePicker(desktop: true), width: 711);
    final stackedField = tester.getRect(find.byType(KezinCombobox<String>));
    final stackedMap = tester.getRect(find.byType(KezinMapPreview));
    expect(stackedMap.top, greaterThan(stackedField.bottom));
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
