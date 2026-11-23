import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

KezinBlockConfirmation _block(
  KezinBlockStatus status, {
  bool blocking = false,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
  VoidCallback? onDone,
  VoidCallback? onReport,
}) => KezinBlockConfirmation(
  status: status,
  title: status == KezinBlockStatus.confirm
      ? 'Заблокировать пользователя?'
      : 'Пользователь заблокирован',
  name: 'Азамат С.',
  body: status == KezinBlockStatus.confirm
      ? 'Пользователь не увидит ваши встречи и не сможет писать вам. '
            'Блокировку можно снять в настройках.'
      : 'Пользователь добавлен в список заблокированных. Управлять списком '
            'можно в настройках.',
  confirmLabel: 'Заблокировать',
  onConfirm: onConfirm ?? () {},
  blocking: blocking,
  cancelLabel: 'Отмена',
  onCancel: onCancel ?? () {},
  doneLabel: 'Готово',
  onDone: onDone ?? () {},
  reportLabel: 'Также пожаловаться',
  onReport: onReport,
);

void main() {
  usePackageAssets();

  testWidgets('confirm: avatar, header, destructive confirm and cancel', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = <String>[];
    await pumpProduct(
      tester,
      _block(
        KezinBlockStatus.confirm,
        onConfirm: () => calls.add('confirm'),
        onCancel: () => calls.add('cancel'),
      ),
      width: 358,
    );
    expect(
      tester.widget<KezinAvatar>(find.byType(KezinAvatar)).size,
      KezinAvatarSize.large,
    );
    expect(
      tester.getSemantics(find.text('Заблокировать пользователя?')),
      isSemantics(isHeader: true),
    );
    final buttons = tester
        .widgetList<KezinButton>(find.byType(KezinButton))
        .toList();
    expect(buttons.map((button) => (button.type, button.tone)), [
      (KezinButtonType.primary, KezinActionTone.destructive),
      (KezinButtonType.outlined, KezinActionTone.normal),
    ]);
    expect(tester.getSize(find.byType(KezinButton).first).width, 358);
    await tester.tap(find.text('Заблокировать'));
    await tester.tap(find.text('Отмена'));
    expect(calls, ['confirm', 'cancel']);
    handle.dispose();
  });

  testWidgets('blocking: confirm loading, cancel disabled', (tester) async {
    await pumpProduct(
      tester,
      _block(KezinBlockStatus.confirm, blocking: true),
    );
    final buttons = tester
        .widgetList<KezinButton>(find.byType(KezinButton))
        .toList();
    expect(buttons.first.loading, isTrue);
    expect(buttons.last.onPressed, isNull);
  });

  testWidgets('blocked: Done and the optional report', (tester) async {
    var reports = 0;
    await pumpProduct(tester, _block(KezinBlockStatus.blocked));
    expect(find.byType(KezinButton), findsOneWidget);
    expect(find.text('Заблокировать'), findsNothing);
    await pumpProduct(
      tester,
      _block(KezinBlockStatus.blocked, onReport: () => reports++),
    );
    expect(
      tester
          .widgetList<KezinButton>(find.byType(KezinButton))
          .map((button) => button.type),
      [KezinButtonType.primary, KezinButtonType.text],
    );
    await tester.tap(find.text('Также пожаловаться'));
    expect(reports, 1);
  });

  testWidgets('the blocked title is a live region; confirm is not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _block(KezinBlockStatus.blocked));
    expect(
      tester.getSemantics(find.text('Пользователь заблокирован')),
      isSemantics(isHeader: true, isLiveRegion: true),
    );
    await pumpProduct(tester, _block(KezinBlockStatus.confirm));
    expect(
      tester.getSemantics(find.text('Заблокировать пользователя?')),
      isNot(isSemantics(isLiveRegion: true)),
    );
    handle.dispose();
  });

  test('every status has a way out', () {
    expect(
      () => KezinBlockConfirmation(
        status: KezinBlockStatus.confirm,
        title: 't',
        name: 'n',
        body: 'b',
        confirmLabel: 'Заблокировать',
        onConfirm: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => KezinBlockConfirmation(
        status: KezinBlockStatus.blocked,
        title: 't',
        name: 'n',
        body: 'b',
        doneLabel: 'Готово',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('unbounded 358; RTL; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _block(KezinBlockStatus.confirm), width: null);
    expect(
      tester.getSize(find.byType(KezinBlockConfirmation)).width,
      KezinSize.productCardWidth,
    );
    await pumpProduct(
      tester,
      _block(KezinBlockStatus.confirm),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(find.byType(KezinAvatar)).dx,
      tester.getTopRight(find.byType(KezinBlockConfirmation)).dx,
    );
    await pumpProduct(
      tester,
      KezinBlockConfirmation(
        status: KezinBlockStatus.confirm,
        title: 'Пайдаланушыны бұғаттау керек пе?',
        name: 'Азамат С.',
        body:
            'Пайдаланушы сіздің кездесулеріңізді көрмейді '
            'және сізге жаза алмайды.',
        confirmLabel: 'Бұғаттау',
        onConfirm: () {},
        cancelLabel: 'Бас тарту',
        onCancel: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'block_confirmation',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing32,
      children: [
        _block(KezinBlockStatus.confirm),
        _block(KezinBlockStatus.blocked, onReport: () {}),
      ],
    ),
    width: 358,
  );
}
