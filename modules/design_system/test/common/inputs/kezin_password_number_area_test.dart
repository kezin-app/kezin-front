import 'dart:ui' show SemanticsAction;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  group('KezinPasswordField', () {
    testWidgets('toggle shows and hides the text, labelled show / hide', (
      tester,
    ) async {
      await pumpField(tester, const KezinPasswordField(label: 'Password'));
      TextField field() => tester.widget<TextField>(find.byType(TextField));

      expect(field().obscureText, isTrue);
      expect(field().enableSuggestions, isFalse);
      expect(field().autocorrect, isFalse);
      expect(find.bySemanticsLabel('Show password'), findsOneWidget);
      expect(
        tester.getSize(find.byType(KezinToggleIconButton)),
        const Size(48, 48),
      );

      await tester.tap(find.byType(KezinToggleIconButton));
      await tester.pump();
      expect(field().obscureText, isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
      expect(
        tester
            .widget<KezinToggleIconButton>(
              find.byType(KezinToggleIconButton),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('desktop theme: as high as a text field beside it', (
      tester,
    ) async {
      Future<double> heightOf(Widget field) async {
        await pumpField(tester, field);
        return tester.getSize(find.byType(KezinFieldControl)).height;
      }

      expect(
        await heightOf(const KezinPasswordField(label: 'P')),
        KezinSize.textFieldMedium + 2 * KezinSpacing.spacing4,
      );
      expect(
        await heightOf(
          const KezinDesktopTheme(child: KezinPasswordField(label: 'P')),
        ),
        await heightOf(const KezinTextField(label: 'E')),
      );
    });

    testWidgets('read-only hides the toggle, disabled disables it', (
      tester,
    ) async {
      await pumpField(
        tester,
        const KezinPasswordField(
          label: 'Password',
          availability: KezinFieldAvailability.readOnly,
        ),
      );
      expect(find.byType(KezinToggleIconButton), findsNothing);

      await pumpField(
        tester,
        const KezinPasswordField(
          label: 'Password',
          availability: KezinFieldAvailability.disabled,
        ),
      );
      expect(
        tester
            .widget<KezinToggleIconButton>(find.byType(KezinToggleIconButton))
            .onChanged,
        isNull,
      );
    });
  });

  group('KezinNumberField', () {
    Future<List<int>> pumpNumber(
      WidgetTester tester, {
      required int value,
      KezinFieldAvailability availability = KezinFieldAvailability.enabled,
    }) async {
      final changes = <int>[];
      await pumpField(
        tester,
        KezinNumberField(
          label: 'Participants',
          value: value,
          min: 2,
          max: 50,
          step: 2,
          helperText: 'From 2 to 50',
          availability: availability,
          onChanged: changes.add,
        ),
      );
      return changes;
    }

    Finder stepper(KezinIcons icon) => find.byWidgetPredicate(
      (widget) => widget is KezinIconButton && widget.icon == icon,
    );

    KezinIconButton button(WidgetTester tester, KezinIcons icon) =>
        tester.widget<KezinIconButton>(
          find.byWidgetPredicate(
            (widget) => widget is KezinIconButton && widget.icon == icon,
          ),
        );

    testWidgets('+ and − change the value by the step', (tester) async {
      final changes = await pumpNumber(tester, value: 4);
      await tester.tap(stepper(KezinIcons.add));
      await tester.tap(stepper(KezinIcons.remove));
      expect(changes, [6, 2]);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('the button at a limit is disabled', (tester) async {
      await pumpNumber(tester, value: 2);
      expect(button(tester, KezinIcons.remove).onPressed, isNull);
      expect(button(tester, KezinIcons.add).onPressed, isNotNull);

      await pumpNumber(tester, value: 50);
      expect(button(tester, KezinIcons.add).onPressed, isNull);
      expect(button(tester, KezinIcons.remove).onPressed, isNotNull);
    });

    testWidgets('read-only disables both buttons', (tester) async {
      await pumpNumber(
        tester,
        value: 4,
        availability: KezinFieldAvailability.readOnly,
      );
      expect(button(tester, KezinIcons.add).onPressed, isNull);
      expect(button(tester, KezinIcons.remove).onPressed, isNull);
    });

    testWidgets('layout: text column + 16 + 48 · 4 · value · 4 · 48', (
      tester,
    ) async {
      await pumpNumber(tester, value: 4);
      final decrement = find.byWidgetPredicate(
        (widget) =>
            widget is KezinIconButton && widget.icon == KezinIcons.remove,
      );
      final increment = find.byWidgetPredicate(
        (widget) => widget is KezinIconButton && widget.icon == KezinIcons.add,
      );
      expect(tester.getSize(decrement), const Size(48, 48));
      expect(tester.getTopRight(increment).dx, 440);
      final value = tester.getRect(find.text('4'));
      expect(value.width, greaterThanOrEqualTo(32));
      expect(value.left - tester.getTopRight(decrement).dx, 4);
      expect(tester.getTopLeft(increment).dx - value.right, 4);
      final labelRight = tester.getTopRight(find.text('Participants')).dx;
      expect(
        tester.getTopLeft(decrement).dx - labelRight,
        greaterThanOrEqualTo(16),
      );
    });

    testWidgets('one adjustable semantics node', (tester) async {
      final changes = await pumpNumber(tester, value: 4);
      final node = tester.getSemantics(find.bySemanticsLabel('Participants'));
      final data = node.getSemanticsData();
      expect(data.value, '4');
      expect(data.increasedValue, '6');
      expect(data.decreasedValue, '2');
      tester.semantics.performAction(
        find.semantics.byLabel('Participants'),
        SemanticsAction.increase,
      );
      expect(changes, [6]);
      // The steppers act through this node only.
      expect(find.bySemanticsLabel('Increase'), findsNothing);
      expect(find.bySemanticsLabel('Decrease'), findsNothing);
    });

    test('a value outside min…max is rejected', () {
      expect(
        () => KezinNumberField(
          label: 'Participants',
          value: 60,
          max: 50,
          onChanged: null,
        ),
        throwsAssertionError,
      );
    });
  });

  group('KezinTextArea', () {
    testWidgets('control grows from 128 and the counter updates', (
      tester,
    ) async {
      await pumpField(
        tester,
        const KezinTextArea(
          label: 'Description',
          helperText: 'Help them prepare',
          maxLength: 1000,
        ),
      );
      expect(tester.getSize(control).height, 128);
      expect(find.text('0 / 1000'), findsOneWidget);

      final text = List.filled(
        12,
        'A long line of meetup description.',
      ).join('\n');
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump();

      expect(tester.getSize(control).height, greaterThan(128));
      expect(find.text('${text.length} / 1000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'has the corners of the text field rounded ends, also focused',
      (tester) async {
        RoundedRectangleBorder shape() =>
            controlDecoration(tester).shape as RoundedRectangleBorder;

        await pumpField(tester, const KezinTextField(label: 'Title'));
        // The single-line field is a pill: its visual corner is half its
        // height.
        expect(shape().borderRadius, KezinShape.radiusFull);
        final expected = BorderRadius.all(
          Radius.circular(tester.getSize(control).height / 2),
        );

        await pumpField(tester, const KezinTextArea(label: 'Description'));
        expect(shape().borderRadius, expected);

        await tester.tap(find.byType(EditableText));
        await tester.pump();
        // Fill, hover layer and focus ring share the radius.
        final layers = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: control, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<ShapeDecoration>()
            .map((decoration) => decoration.shape as RoundedRectangleBorder);
        expect(layers, isNotEmpty);
        expect(
          layers.every((border) => border.borderRadius == expected),
          isTrue,
        );
      },
    );

    testWidgets('error replaces the helper', (tester) async {
      await pumpField(
        tester,
        const KezinTextArea(
          label: 'Description',
          helperText: 'Help them prepare',
          errorText: 'At least 20 characters',
        ),
      );
      expect(find.text('Help them prepare'), findsNothing);
      expect(find.text('At least 20 characters'), findsOneWidget);
    });
  });
}
