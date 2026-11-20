import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/package_assets.dart';
import 'overlay_harness.dart';

const _title = 'Удалить встречу?';
const _text = 'Участники получат уведомление об отмене.';
const _long =
    'Подтвердить участие во встрече и отправить уведомление организатору '
    'со всеми подробностями';

KezinOverlayAction<bool> _confirm({bool destructive = false}) =>
    KezinOverlayAction(label: 'Удалить', value: true, destructive: destructive);
const _cancel = KezinOverlayAction<bool>(label: 'Отмена', value: false);

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;

  Color? surfaceOf(WidgetTester tester, Finder panel) => tester
      .widget<Material>(
        find.descendant(of: panel, matching: find.byType(Material)).first,
      )
      .color;

  group('KezinBottomSheet', () {
    testWidgets('Sheet Medium: handle, title, text, stacked actions; an '
        'action closes with its value; no close with actions', (tester) async {
      bool? result;
      await pumpOverlayHost(tester, (context) async {
        result = await KezinBottomSheet.show<bool>(
          context,
          builder: (_) => const KezinBottomSheet<bool>(
            title: _title,
            content: _text,
            primaryAction: KezinOverlayAction(label: 'Удалить', value: true),
            secondaryAction: _cancel,
          ),
        );
      });
      await openOverlay(tester);
      final sheet = find.byType(KezinBottomSheet<bool>);
      expect(surfaceOf(tester, sheet), scheme.surface);
      expect(find.text(_title), findsOneWidget);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      final primary = tester.getRect(
        find.widgetWithText(KezinButton, 'Удалить'),
      );
      final secondary = tester.getRect(
        find.widgetWithText(KezinButton, 'Отмена'),
      );
      expect(secondary.top, primary.bottom + 8);
      expect(primary.width, 390 - 48);
      expect(tester.getRect(sheet).bottom, 800);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
      expect(sheet, findsNothing);
    });

    testWidgets('close without actions; slot edge to edge', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => const KezinBottomSheet<void>(
            title: _title,
            child: SizedBox(key: Key('slot'), height: 40),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.getRect(find.byKey(const Key('slot'))).width, 390);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinBottomSheet<void>), findsNothing);
    });

    testWidgets('not dismissible: barrier, back and Escape keep it open', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<bool>(
          context,
          dismissible: false,
          builder: (_) => KezinBottomSheet<bool>(
            title: _title,
            primaryAction: _confirm(),
          ),
        ),
      );
      await openOverlay(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(KezinBottomSheet<bool>), findsOneWidget);
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinBottomSheet<bool>), findsNothing);
    });

    testWidgets('dismissible: the barrier closes it with null', (tester) async {
      var result = Object();
      await pumpOverlayHost(tester, (context) async {
        result = Object();
        result =
            await KezinBottomSheet.show<bool>(
              context,
              builder: (_) => const KezinBottomSheet<bool>(title: _title),
            ) ??
            'null';
      });
      await openOverlay(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result, 'null');
    });

    testWidgets('Expanded fills the height; the body scrolls', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => KezinBottomSheet<void>(
            title: _title,
            size: KezinBottomSheetSize.expanded,
            content: _long * 30,
            primaryAction: const KezinOverlayAction(label: 'Готово'),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(find.byType(KezinBottomSheet<void>));
      expect(rect.height, greaterThan(700));
      expect(find.text('Готово'), findsOneWidget);
      expect(tester.getRect(find.text('Готово')).bottom, lessThan(800));
    });

    testWidgets('Expanded, not scrollable: the slot gets the height and no '
        'Close of its own', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => KezinBottomSheet<void>(
            size: KezinBottomSheetSize.expanded,
            scrollable: false,
            child: ListView(
              children: [for (var i = 0; i < 80; i++) Text('$i')],
            ),
          ),
        ),
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(tester.getSize(find.byType(ListView)).height, greaterThan(600));
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(
        () => KezinBottomSheet<void>(
          scrollable: false,
          child: const Text(_title),
        ),
        throwsAssertionError,
        reason: 'medium size',
      );
      expect(
        () => KezinBottomSheet<void>(
          title: _title,
          size: KezinBottomSheetSize.expanded,
          type: KezinBottomSheetType.alert,
          scrollable: false,
        ),
        throwsAssertionError,
        reason: 'alert',
      );
    });

    for (final tone in KezinOverlayTone.values) {
      testWidgets('Alert ${tone.name}: badge, centred texts, Lowest', (
        tester,
      ) async {
        await pumpPanel(
          tester,
          SizedBox(
            width: 440,
            child: KezinBottomSheet<bool>(
              type: KezinBottomSheetType.alert,
              tone: tone,
              title: _title,
              content: _text,
              primaryAction: _confirm(),
              secondaryAction: _cancel,
            ),
          ),
        );
        final sheet = find.byType(KezinBottomSheet<bool>);
        expect(surfaceOf(tester, sheet), scheme.surfaceContainerLowest);
        expect(
          find.byWidgetPredicate((w) => w is KezinIcon && w.icon == tone.icon),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.text(_title)).textAlign,
          TextAlign.center,
        );
      });
    }

    testWidgets('rises above the keyboard', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => const KezinBottomSheet<void>(
            title: _title,
            child: TextField(),
          ),
        ),
      );
      await openOverlay(tester);
      expect(
        tester.getRect(find.byType(KezinBottomSheet<void>)).bottom,
        lessThanOrEqualTo(500),
      );
    });

    testWidgets('reduced motion opens without animation', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinBottomSheet.show<void>(
          context,
          builder: (_) => const KezinBottomSheet<void>(title: _title),
        ),
        reducedMotion: true,
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(find.byType(KezinBottomSheet<void>)).bottom, 800);
    });
  });

  group('KezinDialog', () {
    testWidgets('Standard: header with close, actions side by side, '
        'secondary at the start; Escape closes', (tester) async {
      bool? result = true;
      await pumpOverlayHost(tester, (context) async {
        result = await KezinDialog.show<bool>(
          context,
          builder: (_) => KezinDialog<bool>(
            title: _title,
            description: _text,
            primaryAction: _confirm(destructive: true),
            secondaryAction: _cancel,
          ),
        );
      }, width: 1280);
      await openOverlay(tester);
      final dialog = find.byType(KezinDialog<bool>);
      expect(tester.getSize(dialog).width, 560);
      expect(surfaceOf(tester, dialog), scheme.surface);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      final primary = tester.getRect(
        find.widgetWithText(KezinButton, 'Удалить'),
      );
      final secondary = tester.getRect(
        find.widgetWithText(KezinButton, 'Отмена'),
      );
      expect(secondary.right + 12, primary.left);
      expect(primary.width, secondary.width);
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Удалить'))
            .tone,
        KezinActionTone.destructive,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(result, isNull);
    });

    testWidgets('long labels stack, the primary on top', (tester) async {
      await pumpPanel(
        tester,
        const KezinDialog<bool>(
          title: _title,
          primaryAction: KezinOverlayAction(label: _long, value: true),
          secondaryAction: _cancel,
        ),
        width: 600,
      );
      final primary = tester.getRect(find.widgetWithText(KezinButton, _long));
      final secondary = tester.getRect(
        find.widgetWithText(KezinButton, 'Отмена'),
      );
      expect(secondary.top, primary.bottom + 12);
      expect(primary.width, secondary.width);
    });

    testWidgets('Long fills the height, the content scrolls', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinDialog.show<void>(
          context,
          builder: (_) => KezinDialog<void>(
            title: _title,
            length: KezinDialogLength.long,
            child: Text(_long * 40),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(KezinDialog<void>)).height, 800 - 48);
    });

    testWidgets('Long, not scrollable: a list child gets the height', (
      tester,
    ) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinDialog.show<void>(
          context,
          builder: (_) => KezinDialog<void>(
            title: _title,
            length: KezinDialogLength.long,
            scrollable: false,
            child: ListView(
              children: [for (var i = 0; i < 50; i++) Text('$i')],
            ),
          ),
        ),
        width: 1280,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ListView)).height, greaterThan(500));
    });

    testWidgets('Alert: 400 wide, Lowest, badge, no close', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinAlert.show<bool>(
          context,
          title: _title,
          description: _text,
          tone: KezinOverlayTone.error,
          primaryAction: _confirm(destructive: true),
          secondaryAction: _cancel,
        ),
        width: 1280,
      );
      await openOverlay(tester);
      final dialog = find.byType(KezinDialog<bool>);
      expect(dialog, findsOneWidget);
      expect(tester.getSize(dialog).width, 400);
      expect(surfaceOf(tester, dialog), scheme.surfaceContainerLowest);
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is KezinIcon && w.icon == KezinIcons.statusError,
        ),
        findsOneWidget,
      );
    });

    testWidgets('320 wide at text scale 2: no overflow', (tester) async {
      await pumpOverlayHost(
        tester,
        (context) => KezinDialog.show<bool>(
          context,
          builder: (_) => KezinDialog<bool>(
            title: _long,
            description: _long * 5,
            primaryAction: _confirm(),
            secondaryAction: _cancel,
          ),
        ),
        width: 320,
        textScale: 2,
      );
      await openOverlay(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(KezinDialog<bool>)).width, 272);
    });
  });

  testWidgets('sheet at 320 and text scale 2: no overflow', (tester) async {
    await pumpOverlayHost(
      tester,
      (context) => KezinBottomSheet.show<bool>(
        context,
        builder: (_) => KezinBottomSheet<bool>(
          type: KezinBottomSheetType.alert,
          title: _long,
          content: _long * 5,
          primaryAction: _confirm(),
          secondaryAction: _cancel,
        ),
      ),
      width: 320,
      textScale: 2,
    );
    await openOverlay(tester);
    expect(tester.takeException(), isNull);
  });

  group('KezinAlert', () {
    for (final (width, sheet) in [(390.0, true), (1280.0, false)]) {
      testWidgets('at $width opens a ${sheet ? 'sheet' : 'dialog'} alert '
          'and returns the value', (tester) async {
        bool? result;
        await pumpOverlayHost(tester, (context) async {
          result = await KezinAlert.show<bool>(
            context,
            title: _title,
            description: _text,
            primaryAction: _confirm(),
            secondaryAction: _cancel,
          );
        }, width: width);
        await openOverlay(tester);
        expect(
          find.byType(KezinBottomSheet<bool>),
          sheet ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(KezinDialog<bool>),
          sheet ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.text('Удалить'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });
    }
  });

  group('KezinDrawer', () {
    for (final direction in TextDirection.values) {
      testWidgets('slides in at the end edge (${direction.name}), 480 wide, '
          'full height', (tester) async {
        await pumpOverlayHost(
          tester,
          (context) => KezinDrawer.show<void>(
            context,
            builder: (_) => const KezinDrawer<void>(
              title: 'Детали встречи',
              child: Text(_text),
            ),
          ),
          width: 1280,
          textDirection: direction,
        );
        await openOverlay(tester);
        final rect = tester.getRect(find.byType(KezinDrawer<void>));
        expect(rect.size, const Size(480, 800));
        expect(
          direction == TextDirection.ltr ? rect.right : rect.left,
          direction == TextDirection.ltr ? 1280 : 0,
        );
        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(KezinDrawer<void>), findsNothing);
      });
    }

    testWidgets('loading shows progress and disables the primary', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        const SizedBox(
          height: 700,
          child: KezinDrawer<void>(
            title: 'Детали встречи',
            loading: true,
            primaryAction: KezinOverlayAction(label: 'Сохранить'),
            secondaryAction: KezinOverlayAction(label: 'Отмена'),
            child: Text(_text),
          ),
        ),
        width: 600,
      );
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(find.text(_text), findsNothing);
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Сохранить'))
            .onPressed,
        isNull,
      );
    });
  });

  group('KezinPermissionDialog', () {
    for (final (tap, expected) in [
      ('Разрешить', true),
      ('Не сейчас', false),
      (null, null),
    ]) {
      testWidgets('${tap ?? 'barrier'} returns $expected', (tester) async {
        bool? result = !(expected ?? false);
        await pumpOverlayHost(tester, (context) async {
          result = await KezinPermissionDialog.show(
            context,
            icon: KezinIcons.camera,
            title: 'Разрешить Kezin доступ к камере?',
            description: 'Камера нужна, чтобы отсканировать QR встречи.',
            allowLabel: 'Разрешить',
            notNowLabel: 'Не сейчас',
          );
        });
        await openOverlay(tester);
        final panel = find.byType(KezinPermissionDialog);
        expect(tester.getSize(panel).width, 320);
        expect(surfaceOf(tester, panel), scheme.surfaceContainerHigh);
        if (tap == null) {
          await tester.tapAt(const Offset(5, 5));
        } else {
          await tester.tap(find.text(tap));
        }
        await tester.pumpAndSettle();
        expect(result, expected);
      });
    }
  });
}
