import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _placeholder = 'Написать сообщение';

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;
  final composer = find.byType(KezinMessageComposer);

  KezinIconButton send(WidgetTester tester) =>
      tester.widget<KezinIconButton>(find.byType(KezinIconButton));

  testWidgets('empty: pill, placeholder, send disabled; typing enables it', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var sent = 0;
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () => sent++,
      ),
      width: 560,
    );
    expect(find.text(_placeholder), findsOneWidget);
    expect(send(tester).onPressed, isNull);
    expect(send(tester).icon, KezinIcons.arrowForward);
    expect(send(tester).semanticLabel, 'Отправить сообщение');
    final pill = tester.widget<DecoratedBox>(
      find.descendant(of: composer, matching: find.byType(DecoratedBox)).at(1),
    );
    expect(
      pill.decoration,
      ShapeDecoration(
        color: scheme.surfaceContainerHigh,
        shape: KezinShape.shapeFull,
      ),
    );
    // No attach button (text only, BRQ-09 §3).
    expect(find.byType(KezinIconButton), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(send(tester).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Буду у Медеу к восьми!');
    await tester.pump();
    await tester.tap(find.byType(KezinIconButton));
    expect(sent, 1);
  });

  testWidgets('sending: loading send button', (tester) async {
    final controller = TextEditingController(text: 'Буду у Медеу к восьми!');
    addTearDown(controller.dispose);
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () {},
        sending: true,
      ),
    );
    expect(send(tester).loading, isTrue);
    expect(send(tester).onPressed, isNull);
  });

  testWidgets('disabled: 38 %, read-only, reason line, never sends', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Черновик сообщения');
    addTearDown(controller.dispose);
    var sent = 0;
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () => sent++,
        enabled: false,
        disabledReason: 'Чат закрыт',
      ),
      width: null,
    );
    expect(
      tester.widget<Opacity>(find.byType(Opacity)).opacity,
      KezinState.disabledContent,
    );
    // The reason shows beside the draft, outside the dimmed row.
    expect(find.text('Чат закрыт'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Чат закрыт'),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
    // Read-only: focusable and selectable, not editable.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isTrue);
    expect(field.readOnly, isTrue);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(field.focusNode?.hasFocus, isTrue);
    // A draft never sends while disabled, by button or by key.
    expect(send(tester).onPressed, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, 0);
    expect(tester.getSize(composer).width, KezinSize.productPanelWidth);
  });

  testWidgets('desktop: Enter sends, Shift+Enter adds a line', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var sent = 0;
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () => sent++,
      ),
    );
    await tester.enterText(find.byType(TextField), 'Привет');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(controller.text, 'Привет\n');
    expect(sent, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, 1);
    // Blank text never sends.
    controller.text = '  ';
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, 1);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('phone: Enter does not send', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var sent = 0;
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () => sent++,
      ),
    );
    await tester.enterText(find.byType(TextField), 'Привет');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(sent, 0);
    expect(find.byType(CallbackShortcuts), findsNothing);
  });

  testWidgets('a focus node passed later replaces the own one', (
    tester,
  ) async {
    final controller = TextEditingController();
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () {},
      ),
    );
    final own = tester.widget<TextField>(find.byType(TextField)).focusNode;
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () {},
        focusNode: node,
      ),
    );
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode, node);
    expect(own, isNot(node));
  });

  testWidgets('counter in Error; grows to five lines', (tester) async {
    final controller = TextEditingController(
      text: List.filled(12, 'строка').join('\n'),
    );
    addTearDown(controller.dispose);
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: _placeholder,
        onSend: () {},
        counterText: '2 014 / 2 000',
        counterError: true,
      ),
    );
    expect(
      tester.widget<Text>(find.text('2 014 / 2 000')).style?.color,
      scheme.error,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).maxLines,
      KezinMessageComposer.maxLines,
    );
  });

  testWidgets('RTL mirrors the send arrow; 320 × 2 fits', (tester) async {
    final controller = TextEditingController(text: 'Сәлем!');
    addTearDown(controller.dispose);
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: 'Хабарлама жазу',
        onSend: () {},
      ),
      direction: TextDirection.rtl,
    );
    expect(
      tester
          .widget<Transform>(
            find
                .ancestor(
                  of: find.byType(KezinIconButton),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .storage
          .first,
      -1,
    );
    expect(
      tester.getCenter(find.byType(KezinIconButton)).dx,
      lessThan(tester.getCenter(find.byType(TextField)).dx),
    );
    await pumpProduct(
      tester,
      KezinMessageComposer(
        controller: controller,
        placeholder: 'Хабарлама жазу',
        onSend: () {},
        counterText: '6 / 2 000',
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'message_composer',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinMessageComposer(
          controller: TextEditingController(),
          placeholder: _placeholder,
          onSend: () {},
        ),
        KezinMessageComposer(
          controller: TextEditingController(text: 'Буду у Медеу к восьми!'),
          placeholder: _placeholder,
          onSend: () {},
          sending: true,
        ),
        KezinMessageComposer(
          controller: TextEditingController(),
          placeholder: _placeholder,
          onSend: () {},
          enabled: false,
          disabledReason: 'Чат закрыт',
        ),
      ],
    ),
    width: 560,
  );
}
