import 'dart:ui' show Tristate;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/search/internal/kezin_search_control.dart';
import 'package:design_system/src/common/search/internal/kezin_search_dropdown.dart';
import 'package:design_system/src/common/search/internal/kezin_search_result_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import '../inputs/support/input_harness.dart';

const _rows = [
  KezinSearchResult(text: 'Hike to Kok-Zhailau', meta: 'Meetups'),
  KezinSearchResult(text: 'Medeu trail', meta: 'Places'),
  KezinSearchResult(text: 'Hikes', meta: 'Category'),
];

const _below = Key('below');

final Finder _bar = find.byType(KezinSearchControl);
final Finder _results = find.byType(KezinSearchQuickResults);

/// The panel above a block of page content.
class _Page extends StatelessWidget {
  const _Page({
    required this.presentation,
    this.onSelected,
    this.results = true,
    this.enabled = true,
    this.onSubmitted,
    this.content = KezinSearchResultsContent.suggestions,
    this.rows = _rows,
    this.highlightedIndex,
  });

  final KezinSearchPanelPresentation presentation;
  final ValueChanged<KezinSearchResult>? onSelected;
  final ValueChanged<String>? onSubmitted;
  final bool results;
  final bool enabled;
  final KezinSearchResultsContent content;
  final List<KezinSearchResult> rows;
  final int? highlightedIndex;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KezinSearchPanel(
        presentation: presentation,
        searchBar: KezinSearchBar(
          placeholder: 'Search',
          enabled: enabled,
          onSubmitted: onSubmitted,
        ),
        results: results
            ? KezinSearchQuickResults(
                content: content,
                header: 'Suggestions',
                results: rows,
                onSelected: onSelected,
                emptyTitle: 'Nothing found',
                highlightedIndex: highlightedIndex,
              )
            : null,
      ),
      const SizedBox(key: _below, height: 400),
      KezinButton(label: 'Next', onPressed: () {}),
    ],
  );
}

int? _highlighted(WidgetTester tester) {
  final rows = tester
      .widgetList<KezinSearchResultRow>(find.byType(KezinSearchResultRow))
      .toList();
  final index = rows.indexWhere((row) => row.highlighted);
  return index < 0 ? null : index;
}

Future<void> _focusBar(WidgetTester tester) async {
  await tester.tap(_bar);
  await tester.pump();
}

void main() {
  usePackageAssets();

  group('KezinSearchPanel dropdown', () {
    testWidgets('idle until focused; then results 8 below the bar, '
        'as wide, above the content', (tester) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      final belowBefore = tester.getRect(find.byKey(_below));
      expect(_results, findsNothing);

      await _focusBar(tester);
      expect(_results, findsOneWidget);
      final bar = tester.getRect(_bar);
      final results = tester.getRect(_results);
      expect(results.top - bar.bottom, 8);
      expect(results.left, bar.left);
      expect(results.width, bar.width);
      // The page layout does not move.
      expect(tester.getRect(find.byKey(_below)), belowBefore);
      expect(belowBefore.top, bar.bottom);
      // The results are hit above the content.
      await tester.tap(find.text('Medeu trail'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('↑ ↓ move and wrap, Enter selects, Esc closes', (
      tester,
    ) async {
      final selected = <KezinSearchResult>[];
      await pumpField(
        tester,
        _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          onSelected: selected.add,
        ),
      );
      await _focusBar(tester);
      expect(_highlighted(tester), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_highlighted(tester), 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected, [_rows[1]]);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_results, findsNothing);
      // The focus stays in the text field.
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );

      // Tapping the bar opens it again, without a highlight.
      await _focusBar(tester);
      expect(_results, findsOneWidget);
      expect(_highlighted(tester), isNull);
    });

    testWidgets('a tap outside closes it', (tester) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      expect(_results, findsOneWidget);
      await tester.tapAt(
        tester.getRect(find.byKey(_below)).bottomCenter - const Offset(0, 10),
      );
      await tester.pump();
      expect(_results, findsNothing);
    });

    testWidgets('a tap on a row selects it and keeps the focus', (
      tester,
    ) async {
      final selected = <KezinSearchResult>[];
      await pumpField(
        tester,
        _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          onSelected: selected.add,
        ),
      );
      await _focusBar(tester);
      await tester.tap(find.text('Hikes'));
      await tester.pump();
      expect(selected, [_rows[2]]);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
    });

    testWidgets('Enter without a highlight submits the query', (
      tester,
    ) async {
      String? submitted;
      await pumpField(
        tester,
        _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          onSubmitted: (value) => submitted = value,
        ),
      );
      await _focusBar(tester);
      await tester.enterText(find.byType(EditableText), 'hike');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'hike');
    });

    testWidgets('a disabled bar shows no results', (tester) async {
      await pumpField(
        tester,
        const _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          enabled: false,
        ),
      );
      await tester.tap(_bar);
      await tester.pump();
      expect(_results, findsNothing);
    });
  });

  group('KezinSearchPanel inline', () {
    testWidgets('results under the bar in the flow, 8 apart', (tester) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.inline),
      );
      final bar = tester.getRect(_bar);
      final results = tester.getRect(_results);
      expect(results.top - bar.bottom, 8);
      expect(results.width, bar.width);
      expect(tester.getRect(find.byKey(_below)).top, results.bottom);
    });

    testWidgets('keyboard highlight works inline; Esc clears it', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.inline),
      );
      await _focusBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_highlighted(tester), isNull);
      expect(_results, findsOneWidget);
    });

    testWidgets('idle shows only the bar', (tester) async {
      await pumpField(
        tester,
        const _Page(
          presentation: KezinSearchPanelPresentation.inline,
          results: false,
        ),
      );
      expect(_results, findsNothing);
      expect(
        tester.getRect(find.byKey(_below)).top,
        tester.getRect(_bar).bottom,
      );
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width wide and text scale 2', (
        tester,
      ) async {
        await pumpField(
          tester,
          const _Page(presentation: KezinSearchPanelPresentation.inline),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('KezinSearchPanel review fixes', () {
    bool fieldHasFocus(WidgetTester tester) => tester
        .widget<EditableText>(find.byType(EditableText))
        .focusNode
        .hasFocus;

    testWidgets('dropdown shows again after inline and back', (tester) async {
      for (final presentation in [
        KezinSearchPanelPresentation.dropdown,
        KezinSearchPanelPresentation.inline,
        KezinSearchPanelPresentation.dropdown,
      ]) {
        await pumpField(tester, _Page(presentation: presentation));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      await _focusBar(tester);
      expect(_results, findsOneWidget);
      final bar = tester.getRect(_bar);
      expect(tester.getRect(_results).top - bar.bottom, 8);
    });

    testWidgets('Tab away closes the dropdown and clears the highlight', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(fieldHasFocus(tester), isFalse);
      expect(_results, findsNothing);

      // Back in the field: open again, nothing highlighted.
      await _focusBar(tester);
      expect(_results, findsOneWidget);
      expect(_highlighted(tester), isNull);
    });

    testWidgets('a programmatic unfocus closes the dropdown', (tester) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      expect(_results, findsOneWidget);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(_results, findsNothing);
    });

    testWidgets('Enter on a highlighted row selects it, not submits', (
      tester,
    ) async {
      final selected = <KezinSearchResult>[];
      final submitted = <String>[];
      await pumpField(
        tester,
        _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          onSelected: selected.add,
          onSubmitted: submitted.add,
        ),
      );
      await _focusBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      final handled = await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(handled, isTrue);
      expect(selected, [_rows[0]]);
      expect(submitted, isEmpty);
    });

    testWidgets('without onSelected Enter is left to the field', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isFalse);
    });

    testWidgets('a caller highlightedIndex inside a panel is an error', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _Page(
          presentation: KezinSearchPanelPresentation.inline,
          highlightedIndex: 1,
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('new results after Esc reopen it and reset the highlight', (
      tester,
    ) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_results, findsNothing);

      await pumpField(
        tester,
        const _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          rows: [KezinSearchResult(text: 'Hike')],
        ),
      );
      expect(_results, findsOneWidget);
      expect(_highlighted(tester), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_highlighted(tester), 0);
      await pumpField(
        tester,
        const _Page(
          presentation: KezinSearchPanelPresentation.dropdown,
          content: KezinSearchResultsContent.empty,
        ),
      );
      expect(find.text('Nothing found'), findsOneWidget);
      expect(_highlighted(tester), isNull);
    });

    testWidgets('the field reports expanded and arrows announce the row', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      await _focusBar(tester);
      expect(
        inputSemantics(tester).flagsCollection.isExpanded,
        Tristate.isTrue,
      );

      tester.takeAnnouncements();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        ['Hike to Kok-Zhailau, Meetups', 'Medeu trail, Places'],
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(
        inputSemantics(tester).flagsCollection.isExpanded,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('above the keyboard inset the dropdown scrolls to the '
        'highlighted row', (tester) async {
      await pumpField(
        tester,
        const _Page(presentation: KezinSearchPanelPresentation.dropdown),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 700);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      await _focusBar(tester);
      expect(tester.takeException(), isNull);

      const visibleBottom = 900.0 - 700;
      final viewport = find.descendant(
        of: find.byType(KezinSearchDropdown),
        matching: find.byType(Scrollable),
      );
      final box = tester.getRect(viewport);
      expect(box.bottom, lessThanOrEqualTo(visibleBottom));
      expect(box.top - tester.getRect(_bar).bottom, 8);
      expect(
        tester.getRect(_results).height,
        greaterThan(box.height),
        reason: 'the results are taller than the space and scroll',
      );

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      await tester.pump();
      expect(_highlighted(tester), 2);
      final position = tester.state<ScrollableState>(viewport).position;
      expect(position.pixels, greaterThan(0));
      final row = tester.getRect(find.byType(KezinSearchResultRow).at(2));
      expect(row.top, greaterThanOrEqualTo(box.top - 0.01));
      expect(row.bottom, lessThanOrEqualTo(box.bottom + 0.01));
      expect(tester.takeException(), isNull);
    });
  });
}
