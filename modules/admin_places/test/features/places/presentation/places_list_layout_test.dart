import 'dart:io';

import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/places_ui_harness.dart';

/// The list lays out at the content size of the shell without an overflow or
/// any other Flutter exception, in every interface language, with the seeded
/// places, with the archive dialog open and in its empty and error states.
/// `testWidgets` fails on an overflow by itself.
void main() {
  for (final locale in placesLocales) {
    final l10n = placesL10n(locale);
    final language = locale.languageCode;

    testWidgets('the list lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: locale);

      expect(find.text(SeededPlaces.lake), findsOneWidget);
      expect(find.text(l10n.placesTitle), findsOneWidget);
    });

    testWidgets('the table does not scroll sideways in $language', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: locale);
      // The content area of the 1440 page with the sidebar open.
      tester.view.physicalSize = const Size(1112, 900);
      await tester.pump();

      final scrollables = find.descendant(
        of: find.byWidgetPredicate((widget) => widget is KezinTable),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.right,
        ),
      );
      expect(scrollables, findsWidgets);
      for (final state in tester.stateList<ScrollableState>(scrollables)) {
        expect(state.position.maxScrollExtent, 0);
      }
    });

    testWidgets('the table fits 1280 with a row menu in $language', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: locale);
      expect(find.byType(KezinTableRowMenu), findsNothing);
      // The content area of the 1280 page with the sidebar open.
      tester.view.physicalSize = const Size(952, 900);
      await tester.pump();

      final table = find.byWidgetPredicate((widget) => widget is KezinTable);
      for (final state in tester.stateList<ScrollableState>(
        find.descendant(
          of: table,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.right,
          ),
        ),
      )) {
        expect(state.position.maxScrollExtent, 0);
      }
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is KezinIconButton &&
              widget.semanticLabel ==
                  l10n.placesActionsSemantics(SeededPlaces.lake),
        ),
      );
      await settleAdmin(tester);
      expect(find.text(l10n.placesEdit), findsOneWidget);
      await tester.tap(find.text(l10n.placesArchive));
      await settleAdmin(tester);

      expect(dialogButton(l10n.placesArchive), findsOneWidget);
    });

    testWidgets('the list of Support lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.support);
      await pumpPlaceList(tester, locale: locale);

      expect(buttonLabeled(l10n.placesView), findsWidgets);
    });

    testWidgets('the archive dialog lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: locale);
      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await tester.tap(dialogButton(l10n.placesArchive));
      await tester.pump();

      expect(find.text(l10n.placesReasonError), findsOneWidget);
    });

    testWidgets('the empty state lays out in $language', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      seededPlaceCatalog.removeAll();
      await pumpPlaceList(tester, locale: locale);
      expect(find.text(l10n.placesEmptyTitle), findsOneWidget);
    });

    testWidgets('the error state lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.failNext(PlaceOps.list);
      await pumpPlaceList(tester, locale: locale);
      expect(find.text(l10n.placesErrorTitle), findsOneWidget);
    });

    testWidgets('the list meets WCAG 2.2 AA in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: locale);

      await expectMeetsWcagAa(tester);
    });
  }

  testWidgets('no empty state shows before the first load', (tester) async {
    final l10n = placesL10n(const Locale('en'));
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceList(tester, settle: false);
    for (var frame = 0; frame < 3; frame++) {
      expect(find.text(l10n.placesEmptyTitle), findsNothing);
      await tester.pump();
    }
    await settleAdmin(tester);
  });

  test('no text of the module uses the banned wording or a paid offer', () {
    // Project rule 4: never «проверено», «безопасно», "checked"; BRQ-04 R13:
    // no paid placement, promotion or ranking anywhere in the catalog.
    final banned = [
      'проверено',
      'проверен',
      'безопасно',
      'checked',
      'продвиж',
      'реклам',
      'sponsor',
      'boost',
      'promot',
    ];
    for (final code in ['en', 'ru', 'kk']) {
      // `flutter test` runs from the workspace root or from the package.
      final path = 'lib/l10n/admin_places_$code.arb';
      final file = File(path).existsSync()
          ? File(path)
          : File('modules/admin_places/$path');
      final arb = file.readAsStringSync();
      final text = arb.toLowerCase();
      for (final word in banned) {
        // The key `placeNotConfirmed90Days` is not text; check values only.
        final values = RegExp(
          r'"[^"@][^"]*":\s*"((?:[^"\\]|\\.)*)"',
        ).allMatches(text).map((match) => match.group(1) ?? '').join(' ');
        expect(values, isNot(contains(word)), reason: '$word in $code');
      }
    }
  });
}
