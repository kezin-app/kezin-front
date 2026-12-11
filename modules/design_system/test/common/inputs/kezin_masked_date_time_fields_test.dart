import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/kezin_pair_mask_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../pickers/picker_harness.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('ru'),
}) => pumpPickerApp(
  tester,
  width: 390,
  locale: locale,
  textScale: 1,
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

String _text(WidgetTester tester, [int index = 0]) => tester
    .widget<EditableText>(find.byType(EditableText).at(index))
    .controller
    .text;

void main() {
  group('KezinPairMaskFormatter', () {
    const mask = KezinPairMaskFormatter('.');
    String type(String before, String after) => mask
        .formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(text: after),
        )
        .text;

    test('writes the separator after the second digit', () {
      expect(type('', '1'), '1');
      expect(type('1', '14'), '14.');
      expect(type('14.', '14.1'), '14.1');
      expect(type('14.1', '14.12'), '14.12');
    });

    test('keeps two pairs and digits only', () {
      expect(type('14.12', '14.123'), '14.12');
      expect(type('', 'ab'), '');
      expect(type('', '1412'), '14.12');
    });

    test('Backspace over the separator removes the digit before it', () {
      expect(type('14.', '14'), '1');
      expect(type('14.1', '14.'), '14');
    });
  });

  group('Masked DateField', () {
    Widget date({
      required List<KezinDayMonth?> typed,
      List<DateTime?>? picked,
      DateTime? value,
      VoidCallback? onCompleted,
      String? helperText,
    }) => KezinDateField(
      label: 'Дата',
      value: value,
      inputMode: KezinFieldInputMode.editable,
      masked: true,
      onDayMonthChanged: typed.add,
      onChanged: picked?.add,
      onCompleted: onCompleted,
      firstDate: pickerFirst,
      lastDate: pickerLast,
      currentDate: pickerToday,
      confirmLabel: 'Выбрать дату',
      placeholder: 'ДД.ММ',
      helperText: helperText,
    );

    testWidgets('numeric keyboard, the calendar icon at the end', (
      tester,
    ) async {
      await _pump(tester, date(typed: []));
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.keyboardType, TextInputType.number);
      expect(find.bySemanticsLabel('Открыть календарь'), findsOneWidget);
      expect(find.text('ДД.ММ'), findsOneWidget);
    });

    testWidgets('a complete text is reported at once and completes', (
      tester,
    ) async {
      final typed = <KezinDayMonth?>[];
      var completed = 0;
      await _pump(
        tester,
        date(typed: typed, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '14');
      await tester.pump();
      expect(_text(tester), '14.');
      expect(typed, isEmpty);
      await tester.enterText(find.byType(EditableText), '14.12');
      await tester.pump();
      expect(typed, [(day: 14, month: 12)]);
      expect(completed, 1);
    });

    testWidgets('shows the day and month of the value, without a year', (
      tester,
    ) async {
      await _pump(
        tester,
        date(
          typed: [],
          value: DateTime(2026, 12, 14),
          helperText: 'Суббота, 14 декабря 2026',
        ),
      );
      expect(_text(tester), '14.12');
      expect(find.text('Суббота, 14 декабря 2026'), findsOneWidget);
    });

    testWidgets('a day that does not exist shows the format error', (
      tester,
    ) async {
      final typed = <KezinDayMonth?>[];
      var completed = 0;
      await _pump(
        tester,
        date(typed: typed, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '31.02');
      await tester.pump();
      expect(typed, isEmpty);
      expect(completed, 0);
      expect(find.text('Введите дату в формате 31.12'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '29.02');
      await tester.pump();
      expect(typed, [(day: 29, month: 2)]);
    });

    testWidgets('the icon opens the picker; its day is a full date', (
      tester,
    ) async {
      final typed = <KezinDayMonth?>[];
      final picked = <DateTime?>[];
      await _pump(
        tester,
        date(typed: typed, picked: picked, value: DateTime(2026, 11, 7)),
      );
      await tester.tap(find.bySemanticsLabel('Открыть календарь'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinDatePicker), findsOneWidget);
      await tester.tap(dayCell(20));
      await tester.pump();
      await tester.tap(find.text('Выбрать дату'));
      await tester.pumpAndSettle();
      expect(picked, [DateTime(2026, 11, 20)]);
      expect(typed, isEmpty);
      expect(_text(tester), '20.11');
    });
  });

  group('Masked TimeField', () {
    Widget time({
      required List<TimeOfDay?> changes,
      TimeOfDay? value,
      VoidCallback? onCompleted,
      String? errorText,
    }) => KezinTimeField(
      label: 'Время',
      value: value,
      inputMode: KezinFieldInputMode.editable,
      masked: true,
      onChanged: changes.add,
      onCompleted: onCompleted,
      confirmLabel: 'Готово',
      placeholder: 'ЧЧ:ММ',
      errorText: errorText,
    );

    testWidgets('the mask writes the colon; a complete time completes', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      var completed = 0;
      await _pump(
        tester,
        time(changes: changes, onCompleted: () => completed++),
      );
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.keyboardType, TextInputType.number);
      await tester.enterText(find.byType(EditableText), '10');
      await tester.pump();
      expect(_text(tester), '10:');
      await tester.enterText(find.byType(EditableText), '10:00');
      await tester.pump();
      expect(changes, [const TimeOfDay(hour: 10, minute: 0)]);
      expect(completed, 1);
    });

    testWidgets('"25:00" errors and does not complete', (tester) async {
      final changes = <TimeOfDay?>[];
      var completed = 0;
      await _pump(
        tester,
        time(changes: changes, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '25:00');
      await tester.pump();
      expect(changes, isEmpty);
      expect(completed, 0);
      expect(find.text('Введите время в формате 18:30'), findsOneWidget);
    });

    testWidgets('the clock icon opens the time picker', (tester) async {
      final changes = <TimeOfDay?>[];
      await _pump(
        tester,
        time(changes: changes, value: const TimeOfDay(hour: 8, minute: 0)),
      );
      expect(_text(tester), '08:00');
      await tester.tap(find.bySemanticsLabel('Выбрать время'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinTimePicker), findsOneWidget);
    });

    testWidgets('the text is selected on focus, so typing replaces it', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        KezinTimeField(
          label: 'Время',
          value: const TimeOfDay(hour: 12, minute: 0),
          inputMode: KezinFieldInputMode.editable,
          masked: true,
          focusNode: focus,
          onChanged: changes.add,
          confirmLabel: 'Готово',
        ),
      );
      focus.requestFocus();
      await tester.pump();
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(
        input.controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
    });

    testWidgets('the caller error shows under the field', (tester) async {
      await _pump(
        tester,
        time(
          changes: [],
          value: const TimeOfDay(hour: 8, minute: 0),
          errorText: 'Это время уже прошло',
        ),
      );
      expect(find.text('Это время уже прошло'), findsOneWidget);
    });
  });
}
