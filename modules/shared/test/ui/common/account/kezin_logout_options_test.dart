import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

KezinLogoutOptions _options({
  VoidCallback? onHere,
  VoidCallback? onEverywhere,
  VoidCallback? onCancel,
  KezinLogoutScope? signingOut,
}) => KezinLogoutOptions(
  signingOut: signingOut,
  thisDeviceLabel: 'Только на этом устройстве',
  thisDeviceDescription: 'На других устройствах вход сохранится',
  onThisDevice: onHere ?? () {},
  allDevicesLabel: 'На всех устройствах',
  allDevicesDescription: 'Понадобится войти заново везде',
  onAllDevices: onEverywhere ?? () {},
  cancelLabel: 'Отмена',
  onCancel: onCancel ?? () {},
);

void main() {
  usePackageAssets();

  testWidgets('two options, the second destructive, then Cancel', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpProduct(
      tester,
      _options(
        onHere: () => calls.add('here'),
        onEverywhere: () => calls.add('everywhere'),
        onCancel: () => calls.add('cancel'),
      ),
    );
    final rows = tester
        .widgetList<KezinSettingsRow>(find.byType(KezinSettingsRow))
        .toList();
    expect(rows.map((row) => row.leadingIcon), [
      KezinIcons.person,
      KezinIcons.close,
    ]);
    expect(rows.map((row) => row.tone), [
      KezinActionTone.normal,
      KezinActionTone.destructive,
    ]);
    expect(
      rows.map((row) => row.accessory),
      everyElement(
        KezinSettingsAccessory.none,
      ),
    );
    final cancel = tester.widget<KezinButton>(find.byType(KezinButton));
    expect(cancel.type, KezinButtonType.secondary);
    expect(tester.getSize(find.byType(KezinButton)).width, 408);
    await tester.tap(find.text('Только на этом устройстве'));
    await tester.tap(find.text('На всех устройствах'));
    await tester.tap(find.text('Отмена'));
    expect(calls, ['here', 'everywhere', 'cancel']);
    expect(
      tester.getTopLeft(find.byType(KezinButton)).dy -
          tester.getBottomLeft(find.byType(KezinSettingsRow).last).dy,
      16,
    );
  });

  testWidgets('signing out: the tapped option loads, the rest is off', (
    tester,
  ) async {
    for (final scope in KezinLogoutScope.values) {
      final calls = <String>[];
      await pumpProduct(
        tester,
        _options(
          signingOut: scope,
          onHere: () => calls.add('here'),
          onEverywhere: () => calls.add('everywhere'),
          onCancel: () => calls.add('cancel'),
        ),
      );
      final rows = tester
          .widgetList<KezinSettingsRow>(find.byType(KezinSettingsRow))
          .toList();
      final here = scope == KezinLogoutScope.thisDevice;
      expect(rows.map((row) => row.loading), [here, !here], reason: '$scope');
      expect(rows.map((row) => row.enabled), [here, !here], reason: '$scope');
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Только на этом устройстве'));
      await tester.tap(find.text('На всех устройствах'));
      await tester.tap(find.text('Отмена'));
      expect(calls, isEmpty, reason: '$scope');
    }
  });

  testWidgets('unbounded 408; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _options(), width: null);
    expect(
      tester.getSize(find.byType(KezinLogoutOptions)).width,
      KezinSize.productListWidth,
    );
    await pumpProduct(
      tester,
      KezinLogoutOptions(
        thisDeviceLabel: 'Тек осы құрылғыда',
        thisDeviceDescription: 'Басқа құрылғыларда кіру сақталады',
        onThisDevice: () {},
        allDevicesLabel: 'Барлық құрылғыларда',
        allDevicesDescription: 'Барлық жерде қайта кіру керек болады',
        onAllDevices: () {},
        cancelLabel: 'Бас тарту',
        onCancel: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens('logout_options', _options);
}
