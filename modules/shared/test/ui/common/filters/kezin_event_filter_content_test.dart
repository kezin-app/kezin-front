import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/ui/common/filters/internal/kezin_filter_options_check.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';
import 'filter_samples.dart';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

void main() {
  usePackageAssets();

  testWidgets('BRQ-03 S3 groups in BRQ order; no gender or age filter', (
    tester,
  ) async {
    await pumpProduct(tester, eventFilters());
    final titles = ['Город', 'Интересы', 'Когда', 'Язык встречи', 'Места'];
    final tops = [
      for (final title in titles) tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.byType(KezinFilterGroup), findsNWidgets(5));
    expect(find.byType(KezinDivider), findsNWidgets(4));
    for (final forbidden in ['Пол', 'Возраст', 'Мужской', 'Женский']) {
      expect(find.text(forbidden), findsNothing);
    }
    expect(find.byType(KezinRadio<String>), findsNWidgets(2));
    expect(find.byType(KezinFilterChip), findsNWidgets(8));
    expect(find.byType(KezinChoiceChip), findsNWidgets(4));
    expect(find.byType(KezinSwitch), findsOneWidget);
  });

  testWidgets('city is one choice; chips report id and selection', (
    tester,
  ) async {
    final log = <String>[];
    await pumpProduct(tester, eventFilters(log: log));
    await tester.tap(find.text('Астана'));
    await tester.tap(find.text('Бег'));
    await tester.tap(find.text('Походы'));
    await tester.tap(find.text('English'));
    await tester.tap(find.text('Русский'));
    await tester.tap(find.text('Только встречи, где есть места'));
    expect(log, [
      'city astana',
      'interest run true',
      'interest hike false',
      'language en true',
      'language ru false',
      'seats true',
    ]);
  });

  testWidgets('date: one choice, a repeated tap is a no-op; own dates '
      'always asks for the range picker', (tester) async {
    final log = <String>[];
    await pumpProduct(tester, eventFilters(log: log));
    await tester.tap(find.text('Завтра'));
    await tester.tap(find.text('Сегодня'));
    await tester.tap(find.text('Свои даты'));
    expect(log, ['date tomorrow', 'custom dates']);
    final selected = tester
        .widgetList<KezinChoiceChip>(find.byType(KezinChoiceChip))
        .where((chip) => chip.selected)
        .map((chip) => chip.label);
    expect(selected, ['Сегодня']);
    // The selected own-dates chip reopens the picker instead of clearing.
    log.clear();
    await pumpProduct(
      tester,
      eventFilters(log: log, selectedDateId: 'range'),
    );
    await tester.tap(find.text('Свои даты'));
    expect(log, ['custom dates']);
    expect(
      () => KezinEventFilterContent(
        cityTitle: 'Город',
        cityOptions: cityOptions,
        selectedCityId: null,
        onCityChanged: (_) {},
        interestsTitle: 'Интересы',
        interestOptions: interestOptions,
        selectedInterestIds: const {},
        onInterestChanged: (_, _) {},
        dateTitle: 'Когда',
        dateOptions: dateOptions,
        selectedDateId: null,
        onDateChanged: (_) {},
        customDateId: _runtime('range'),
        languageTitle: 'Язык встречи',
        languageOptions: languageOptions,
        selectedLanguageIds: const {},
        onLanguageChanged: (_, _) {},
        freeSeatsTitle: 'Места',
        freeSeatsLabel: 'Только встречи, где есть места',
        freeSeatsOnly: false,
        onFreeSeatsChanged: (_) {},
      ),
      throwsAssertionError,
      reason: 'customDateId needs onCustomDateTap',
    );
  });

  testWidgets('empty Interests or Language list hides its group', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      eventFilters(interests: const [], languages: const []),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Интересы'), findsNothing);
    expect(find.text('Язык встречи'), findsNothing);
    expect(find.byType(KezinFilterGroup), findsNWidgets(3));
    expect(find.byType(KezinDivider), findsNWidgets(2));
  });

  testWidgets('empty helper and description hide like null', (tester) async {
    await pumpProduct(
      tester,
      eventFilters(languageHelper: '', freeSeatsDescription: ''),
    );
    expect(find.text('Можно выбрать несколько'), findsNothing);
    expect(
      tester.widget<KezinSwitch>(find.byType(KezinSwitch)).description,
      isNull,
    );
    expect(
      tester
          .widgetList<KezinFilterGroup>(find.byType(KezinFilterGroup))
          .every((group) => group.helper == null),
      isTrue,
    );
  });

  testWidgets('asserts: options, unique ids, known selections', (
    tester,
  ) async {
    Future<void> expectAssert(Widget widget) async {
      // Bounded, so the error widget does not overflow the stage.
      await pumpProduct(tester, bounded(widget, height: 100));
      expect(tester.takeException(), isAssertionError);
    }

    expect(
      () => kezinCheckFilterOptions('City', const [], const []),
      throwsAssertionError,
    );
    await expectAssert(
      eventFilters(
        cities: const [
          KezinFilterOption(id: 'almaty', label: 'Алматы'),
          KezinFilterOption(id: 'almaty', label: 'Алматы 2'),
        ],
      ),
    );
    await expectAssert(eventFilters(selectedCityId: 'shymkent'));
    await expectAssert(eventFilters(selectedInterestIds: {'chess'}));
    await expectAssert(eventFilters(selectedDateId: 'yesterday'));
    await expectAssert(eventFilters(selectedLanguageIds: {'de'}));
    expect(
      () => KezinFilterOption(id: 'x', label: _runtime('')),
      throwsAssertionError,
    );
  });

  testWidgets('semantics: group titles are headers, selection announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, eventFilters());
    expect(
      tester.getSemantics(find.text('Когда')),
      isSemantics(isHeader: true, label: 'Когда'),
    );
    expect(
      tester.getSemantics(find.text('Сегодня')),
      isSemantics(
        label: 'Сегодня',
        isSelected: true,
        hasSelectedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Походы')),
      isSemantics(label: 'Походы', isSelected: true, hasSelectedState: true),
    );
    handle.dispose();
  });

  testWidgets('every chip group is announced with its title', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, eventFilters());
    for (final (chip, title) in [
      ('Бег', 'Интересы'),
      ('Завтра', 'Когда'),
      ('English', 'Язык встречи'),
    ]) {
      var node = tester.getSemantics(find.text(chip)).parent;
      while (node != null && node.label != title) {
        node = node.parent;
      }
      expect(node, isNotNull, reason: '$chip in the group $title');
    }
    handle.dispose();
  });

  testWidgets('keyboard: Tab reaches a chip, Space toggles it', (
    tester,
  ) async {
    final log = <String>[];
    await pumpProduct(tester, eventFilters(log: log));
    bool focused(String label) =>
        Focus.maybeOf(tester.element(find.text(label)))?.hasPrimaryFocus ??
        false;
    for (var i = 0; i < 20 && !focused('Бег'); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focused('Бег'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(log, ['interest run true']);
  });

  testWidgets('RTL mirrors; 320 × 2 does not overflow', (tester) async {
    await pumpProduct(tester, eventFilters(), direction: TextDirection.rtl);
    expect(tester.takeException(), isNull);
    final box = tester.getRect(find.byType(KezinEventFilterContent));
    final chip = tester.getRect(
      find.ancestor(
        of: find.text('Бег'),
        matching: find.byType(KezinFilterChip),
      ),
    );
    expect(chip.right, closeTo(box.right, 1));
    await pumpProduct(tester, eventFilters(), width: 320, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  productGoldens('event_filter_content', eventFilters);
}
