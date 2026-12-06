import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/places/presentation/widgets/common/internal/kezin_location_picker_layout.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _title = 'Выбрать место';
const _cancel = 'Отмена';

/// BRQ-04 S7 step 4 «Choose this place».
const _choose = 'Выбрать это место';
const _address = 'Алматы, Казахстан';

/// The screen's place search.
Widget _search({String? value}) => KezinCombobox<String>(
  label: 'Название или адрес',
  options: [if (value != null) KezinSelectOption(value: value, label: value)],
  value: value,
  placeholder: 'Найти место',
);

void main() {
  usePackageAssets();

  testWidgets('release fallbacks: an empty name or empty error texts hide '
      'their block', (tester) async {
    Widget layout(KezinLocationPickerStatus status) =>
        KezinLocationPickerLayout(
          desktop: false,
          title: _title,
          target: KezinLocationPickerTarget.visit,
          status: status,
          search: _search(),
          cancelLabel: _cancel,
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: () {},
          visitLabel: null,
          meetLabel: null,
          onTargetChanged: null,
          results: null,
          selectedLabel: 'Выбранное место',
          selectedName: '',
          selectedAddress: _address,
          map: null,
          errorTitle: '',
          errorMessage: '',
          retryLabel: 'Повторить',
          onRetry: () {},
        );
    await pumpProduct(tester, layout(KezinLocationPickerStatus.selected));
    expect(tester.takeException(), isNull);
    expect(find.text('Выбранное место'), findsNothing);
    expect(find.text(_address), findsNothing);
    await pumpProduct(tester, layout(KezinLocationPickerStatus.error));
    expect(find.byType(KezinStateView), findsNothing);
    expect(find.text('Повторить'), findsNothing);
  });
}
