import 'dart:ui' show SemanticsValidationResult, Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_panel.dart';
import 'package:design_system/src/common/inputs/internal/kezin_picker_row.dart';
import 'package:design_system/src/common/overlays/internal/kezin_popover_layout.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../pickers/picker_harness.dart';
import 'support/selection_harness.dart';

const _options = [
  KezinSelectOption(value: 'hike', label: 'Hiking'),
  KezinSelectOption(value: 'board', label: 'Board games'),
  KezinSelectOption(value: 'run', label: 'Running'),
  KezinSelectOption(value: 'cinema', label: 'Cinema'),
];

final List<KezinSelectOption<String>> _forty = [
  for (var i = 1; i <= 40; i++)
    KezinSelectOption(value: 'o$i', label: 'Option $i'),
];

Widget _select(
  List<String?> changes, {
  List<KezinSelectOption<String>> options = _options,
  KezinFieldInputMode mode = KezinFieldInputMode.picker,
  String? emptyText,
  String? value,
  bool clearable = false,
}) => SelectionHost<String?>(
  initial: value,
  changes: changes,
  builder: (value, onChanged) => KezinSelectField<String>(
    label: 'Category',
    options: options,
    value: value,
    onChanged: onChanged,
    inputMode: mode,
    placeholder: 'Not selected',
    emptyText: emptyText,
    clearable: clearable,
  ),
);

/// Records screen-reader announcements.
List<String> _announcements(WidgetTester tester) {
  final announcements = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message as Map)['data'] as Map;
        if (data['message'] is String) {
          announcements.add(data['message'] as String);
        }
      },
    );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return announcements;
}

/// A caller that searches remotely: "load" is loading, "fail" an error,
/// anything else filters the options.
class _RemoteCombobox extends StatefulWidget {
  const _RemoteCombobox({required this.mode, required this.queries});

  final KezinFieldInputMode mode;
  final List<String> queries;

  @override
  State<_RemoteCombobox> createState() => _RemoteComboboxState();
}

class _RemoteComboboxState extends State<_RemoteCombobox> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final status = switch (_query) {
      'load' => KezinComboboxStatus.loading,
      'fail' => KezinComboboxStatus.error,
      _ => KezinComboboxStatus.results,
    };
    return KezinCombobox<String>(
      label: 'Category',
      inputMode: widget.mode,
      options: [
        for (final option in _options)
          if (option.label.toLowerCase().contains(_query)) option,
      ],
      status: status,
      onQueryChanged: (query) {
        widget.queries.add(query);
        setState(() => _query = query);
      },
      placeholder: 'Not selected',
      searchPlaceholder: 'Search',
      loadingText: 'Searching…',
      emptyText: 'Nothing found',
      failureText: "Couldn't load",
    );
  }
}

Future<void> _typeInSearchBar(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(KezinSearchBar),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  usePackageAssets();

  group('long lists scroll', () {
    testWidgets('editable dropdown: ↑ highlights the last row in view', (
      tester,
    ) async {
      final changes = <String?>[];
      await pumpSelection(
        tester,
        _select(changes, options: _forty, mode: KezinFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Option 40')).bottom, lessThan(900));
      await tester.tap(find.text('Option 40'));
      await tester.pumpAndSettle();
      expect(changes, ['o40']);
    });

    for (final width in [390.0, 1280.0]) {
      testWidgets('picker list at $width scrolls to the last option', (
        tester,
      ) async {
        final changes = <String?>[];
        await pumpSelection(
          tester,
          _select(changes, options: _forty),
          width: width,
        );
        await tester.tap(find.text('Not selected'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Option 40'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Option 40'));
        await tester.pumpAndSettle();
        expect(changes, ['o40']);
      });
    }
  });

  group('empty options', () {
    testWidgets('with emptyText the list opens and says so', (tester) async {
      await pumpSelection(
        tester,
        _select([], options: const [], emptyText: 'No categories yet'),
      );
      await tester.tap(find.text('Not selected'));
      await tester.pumpAndSettle();
      expect(find.text('No categories yet'), findsOneWidget);
    });

    testWidgets('without emptyText the row cannot expand', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSelection(tester, _select([], options: const []));
      expect(find.byType(KezinIcon), findsNothing);
      final data = tester
          .getSemantics(find.byType(FocusableActionDetector))
          .getSemanticsData();
      expect(data.flagsCollection.isExpanded, Tristate.none);
      await tester.tap(find.text('Not selected'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinBottomSheet<String>), findsNothing);
      handle.dispose();
    });

    test('a searchable list needs an emptyText', () {
      expect(
        () => KezinOptionsPanel<String>(
          source: ValueNotifier((
            options: _options,
            selected: const <String>[],
            status: null,
            statusText: null,
          )),
          multiple: false,
          sheet: false,
          searchPlaceholder: 'Search',
        ),
        throwsAssertionError,
      );
    });
  });

  group('Combobox Picker with a remote search', () {
    for (final width in [390.0, 1280.0]) {
      testWidgets('at $width: query reported, loading, error, results', (
        tester,
      ) async {
        final queries = <String>[];
        await pumpSelection(
          tester,
          _RemoteCombobox(mode: KezinFieldInputMode.picker, queries: queries),
          width: width,
        );
        await tester.tap(find.byType(KezinPickerRow));
        await tester.pumpAndSettle();
        await _typeInSearchBar(tester, 'load');
        expect(queries.last, 'load');
        expect(find.text('Searching…'), findsOneWidget);
        await _typeInSearchBar(tester, 'fail');
        expect(find.text("Couldn't load"), findsOneWidget);
        await _typeInSearchBar(tester, 'run');
        expect(find.text('Running'), findsOneWidget);
        expect(find.text('Hiking'), findsNothing);
      });
    }
  });

  group('Suggest field', () {
    testWidgets('a chosen label without a typed query is not "no results"', (
      tester,
    ) async {
      await pumpSelection(
        tester,
        const KezinCombobox<String>(
          label: 'Category',
          options: [],
          value: 'hike',
          valueLabel: 'Hiking',
          emptyText: 'Nothing found',
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsNothing);
    });

    testWidgets('read-only ignores ↓; ↑ opens a closed list', (tester) async {
      await pumpSelection(
        tester,
        const KezinSelectField<String>(
          label: 'Category',
          options: _options,
          value: 'hike',
          inputMode: KezinFieldInputMode.editable,
          availability: KezinFieldAvailability.readOnly,
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);

      await pumpSelection(
        tester,
        _select([], mode: KezinFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.text('Board games'), findsOneWidget);
    });

    testWidgets('the count is announced again when the list reopens', (
      tester,
    ) async {
      final announcements = _announcements(tester);
      await pumpSelection(
        tester,
        _select([], mode: KezinFieldInputMode.editable),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        announcements.where((message) => message == '4 results'),
        hasLength(2),
      );
    });

    testWidgets('Combobox shows its success text', (tester) async {
      await pumpSelection(
        tester,
        const KezinCombobox<String>(
          label: 'Category',
          options: _options,
          value: 'hike',
          successText: 'Saved',
        ),
      );
      expect(find.text('Saved'), findsOneWidget);
    });
  });

  group('Picker row', () {
    testWidgets('120 wide: the pill goes under the label', (tester) async {
      await pumpSelection(tester, _select([], value: 'board'), width: 152);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Board games')).dy,
        greaterThan(tester.getBottomLeft(find.text('Category')).dy),
      );
    });

    testWidgets('clearable: the clear button reports null', (tester) async {
      final changes = <String?>[];
      await pumpSelection(
        tester,
        _select(changes, value: 'hike', clearable: true),
      );
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(changes, [null]);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });
  });

  group('MultiSelect', () {
    Widget multi(
      List<List<String>> changes, {
      List<String> values = const [],
      ValueNotifier<List<String>>? external,
    }) => SelectionHost<List<String>>(
      initial: values,
      changes: changes,
      value: external,
      builder: (value, onChanged) => KezinMultiSelect<String>(
        label: 'Interests',
        options: _options,
        values: value,
        onChanged: onChanged,
        addLabel: 'Add',
        doneLabel: 'Done',
      ),
    );

    testWidgets('values outside the options survive removal and toggles', (
      tester,
    ) async {
      final changes = <List<String>>[];
      await pumpSelection(tester, multi(changes, values: ['ghost', 'hike']));
      // The unknown value has a chip of its own.
      expect(find.widgetWithText(KezinInputChip, 'ghost'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remove Hiking'));
      await tester.pumpAndSettle();
      expect(changes.last, ['ghost']);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();
      expect(changes.last, ['ghost', 'run']);
    });

    testWidgets('a value outside the options is shown and removable', (
      tester,
    ) async {
      final changes = <List<String>>[];
      await pumpSelection(tester, multi(changes, values: ['ghost', 'hike']));
      final chips = tester.widgetList<KezinInputChip>(
        find.byType(KezinInputChip),
      );
      expect([for (final chip in chips) chip.label], ['Hiking', 'ghost']);
      await tester.tap(find.bySemanticsLabel('Remove ghost'));
      await tester.pumpAndSettle();
      expect(changes.last, ['hike']);
    });

    testWidgets('the open list follows the caller', (tester) async {
      final external = ValueNotifier<List<String>>(const []);
      addTearDown(external.dispose);
      await pumpSelection(tester, multi([], external: external), width: 1280);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      external.value = ['board'];
      await tester.pumpAndSettle();
      final board = tester.widget<KezinCheckbox>(
        find.widgetWithText(KezinCheckbox, 'Board games'),
      );
      expect(board.selection, KezinCheckboxSelection.checked);
    });

    testWidgets('without onChanged: no Add, no remove', (tester) async {
      await pumpSelection(
        tester,
        const KezinMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: ['hike'],
          addLabel: 'Add',
          doneLabel: 'Done',
        ),
      );
      expect(find.byType(KezinAssistChip), findsNothing);
      expect(
        tester.widget<KezinInputChip>(find.byType(KezinInputChip)).onRemoved,
        isNull,
      );
    });

    testWidgets('success text, invalid semantics, focus node and autofocus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpSelection(
        tester,
        KezinMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: const [],
          onChanged: (_) {},
          addLabel: 'Add',
          doneLabel: 'Done',
          successText: 'Saved',
          focusNode: focus,
          autofocus: true,
        ),
      );
      expect(find.text('Saved'), findsOneWidget);
      expect(focus.hasFocus, isTrue);

      await pumpSelection(
        tester,
        KezinMultiSelect<String>(
          label: 'Interests',
          options: _options,
          values: const [],
          onChanged: (_) {},
          addLabel: 'Add',
          doneLabel: 'Done',
          errorText: 'Choose one',
        ),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Interests'))
          .getSemanticsData();
      expect(data.validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });
  });

  group('Parsed fields', () {
    Widget date(
      List<DateTime?> changes, {
      DateTime? value,
      KezinFieldInputMode mode = KezinFieldInputMode.editable,
      SelectableDayPredicate? predicate,
    }) => SelectionHost<DateTime?>(
      initial: value,
      changes: changes,
      builder: (value, onChanged) => KezinDateField(
        label: 'Date',
        value: value,
        onChanged: onChanged,
        firstDate: pickerFirst,
        lastDate: pickerLast,
        currentDate: pickerToday,
        selectableDayPredicate: predicate,
        confirmLabel: 'Done',
        inputMode: mode,
      ),
    );

    testWidgets('blur reads the typed date', (tester) async {
      final changes = <DateTime?>[];
      await pumpSelection(tester, date(changes));
      await tester.enterText(find.byType(EditableText), '11/7/2026');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(changes, [DateTime(2026, 11, 7)]);
    });

    testWidgets('typed then chevron: picker on the typed day, no early read', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await pumpSelection(tester, date(changes), width: 1280);
      await tester.enterText(find.byType(EditableText), '11/9/2026');
      await tester.tap(find.byType(KezinIconButton));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<KezinDatePicker>(find.byType(KezinDatePicker))
            .initialDate,
        DateTime(2026, 11, 9),
      );
      expect(changes, isEmpty);
      expect(find.textContaining('Enter the date'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(changes, [DateTime(2026, 11, 9)]);
    });

    testWidgets('the shown date follows a locale change', (tester) async {
      final field = date([], value: DateTime(2026, 11, 7));
      await pumpPickerApp(tester, width: 390, child: field);
      expect(fieldText(tester), '11/7/2026');
      await pumpPickerApp(
        tester,
        width: 390,
        locale: const Locale('ru'),
        child: field,
      );
      expect(fieldText(tester), '07.11.2026');
    });

    testWidgets('a day rejected by the predicate is "not available"', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await pumpSelection(
        tester,
        date(changes, predicate: (day) => day.weekday < DateTime.saturday),
      );
      await tester.enterText(find.byType(EditableText), '11/7/2026');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('This day is not available'), findsOneWidget);
      expect(changes, isEmpty);
    });

    testWidgets('re-picking the same day of a value with a time is no change', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await pumpSelection(
        tester,
        date(
          changes,
          value: DateTime(2026, 11, 7, 15, 30),
          mode: KezinFieldInputMode.picker,
        ),
      );
      await tester.tap(find.byType(KezinPickerRow));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    Widget range(
      List<DateTimeRange?> changes, {
      SelectableDayPredicate? predicate,
    }) => SelectionHost<DateTimeRange?>(
      initial: null,
      changes: changes,
      builder: (value, onChanged) => KezinDateRangeField(
        label: 'Period',
        value: value,
        onChanged: onChanged,
        firstDate: pickerFirst,
        lastDate: pickerLast,
        selectableDayPredicate: predicate,
        applyLabel: 'Apply',
        cancelLabel: 'Cancel',
        inputMode: KezinFieldInputMode.editable,
      ),
    );

    testWidgets('a typed period across an unavailable day is rejected', (
      tester,
    ) async {
      final changes = <DateTimeRange?>[];
      await pumpSelection(
        tester,
        range(changes, predicate: (day) => day.weekday < DateTime.saturday),
      );
      await tester.enterText(
        find.byType(EditableText),
        '11/6/2026 - 11/9/2026',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('This day is not available'), findsOneWidget);
      expect(changes, isEmpty);
    });

    testWidgets('a yearless start across New Year takes the year before', (
      tester,
    ) async {
      final changes = <DateTimeRange?>[];
      await pumpSelection(tester, range(changes), locale: const Locale('ru'));
      await tester.enterText(find.byType(EditableText), '28.12 – 03.01.2027');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(changes, [
        DateTimeRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
      ]);
    });

    testWidgets('typed minutes off the minute step are rejected', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      await pumpSelection(
        tester,
        SelectionHost<TimeOfDay?>(
          initial: null,
          changes: changes,
          builder: (value, onChanged) => KezinTimeField(
            label: 'Start',
            value: value,
            onChanged: onChanged,
            confirmLabel: 'Done',
            minuteStep: 5,
            inputMode: KezinFieldInputMode.editable,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '8:07');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Choose minutes in steps of 5'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '8:10');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(changes, [const TimeOfDay(hour: 8, minute: 10)]);
    });
  });

  group('KezinPopoverLayout.alignEnd', () {
    const surfaceKey = Key('surface');

    Future<Offset> place(
      WidgetTester tester, {
      required Rect anchor,
      bool alignEnd = true,
      TextDirection direction = TextDirection.ltr,
      KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 1000,
              height: 600,
              child: CustomMultiChildLayout(
                delegate: KezinPopoverLayout(
                  anchor: anchor,
                  bounds: const Rect.fromLTWH(8, 8, 984, 584),
                  placement: placement,
                  textDirection: direction,
                  arrow: false,
                  gap: 4,
                  alignEnd: alignEnd,
                ),
                children: [
                  LayoutId(
                    id: KezinPopoverSlot.surface,
                    child: const SizedBox(
                      key: surfaceKey,
                      width: 280,
                      height: 100,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.byKey(surfaceKey));
    }

    const anchor = Rect.fromLTWH(500, 100, 100, 40);

    testWidgets('LTR: end edges meet; RTL: start edges', (tester) async {
      expect(await place(tester, anchor: anchor), const Offset(320, 144));
      expect(
        await place(tester, anchor: anchor, direction: TextDirection.rtl),
        const Offset(500, 144),
      );
    });

    testWidgets('clamped to the bounds near an edge', (tester) async {
      expect(
        await place(tester, anchor: const Rect.fromLTWH(20, 100, 100, 40)),
        const Offset(8, 144),
      );
    });

    testWidgets('ignored for start / end placements', (tester) async {
      final aligned = await place(
        tester,
        anchor: anchor,
        placement: KezinPopoverPlacement.end,
      );
      final centred = await place(
        tester,
        anchor: anchor,
        alignEnd: false,
        placement: KezinPopoverPlacement.end,
      );
      expect(aligned, centred);
    });
  });
}
