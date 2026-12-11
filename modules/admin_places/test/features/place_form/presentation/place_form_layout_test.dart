import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/places_ui_harness.dart';

/// The form lays out at the content size of the shell without an overflow, in
/// every interface language, for each kind, for a read-only role and with
/// errors showing; and every picker opens as an overlay above the content
/// (project rule "Design").
/// The select fields of the form (the type argument differs).
final _selects = find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString().startsWith('KezinSelectField'),
);

void main() {
  for (final locale in placesLocales) {
    final l10n = placesL10n(locale);
    final language = locale.languageCode;

    for (final (name, placeId) in [
      ('a nature place', SeededPlaces.lakeId),
      ('a venue', SeededPlaces.taryId),
      ('an archived venue', SeededPlaces.arenaId),
      ('a new place', 'new'),
    ]) {
      testWidgets('the form of $name lays out in $language', (tester) async {
        await startPlacesEnvironment(AdminStaffRole.moderator);
        await pumpPlaceForm(tester, placeId: placeId, locale: locale);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.placeFormBack), findsOneWidget);
      });
    }

    testWidgets('the form of Support lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.support);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.taryId,
        locale: locale,
      );

      expect(find.text(l10n.placeFormReadOnlyRole), findsOneWidget);
    });

    testWidgets('the form with errors lays out in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);
      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await tester.pump();

      expect(find.text(l10n.placeFormIssuesSummary), findsOneWidget);
    });

    testWidgets('the form meets WCAG 2.2 AA in $language', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.taryId,
        locale: locale,
      );

      await expectMeetsWcagAa(tester);
    });
  }

  testWidgets('Save stays in view while the long form scrolls', (
    tester,
  ) async {
    final l10n = placesL10n(const Locale('en'));
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceForm(tester, placeId: SeededPlaces.taryId);
    final save = buttonLabeled(l10n.placeFormSave).hitTestable();
    expect(save, findsOneWidget);
    final before = tester.getRect(save);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -2000),
    );
    await tester.pump();

    expect(find.text(l10n.placeFormBack).hitTestable(), findsNothing);
    expect(tester.getRect(save), before);
  });

  testWidgets('the map point dialog is a panel, not as wide as the window', (
    tester,
  ) async {
    final l10n = placesL10n(const Locale('en'));
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceForm(tester, placeId: 'new');
    await tapVisible(tester, buttonLabeled(l10n.placeFormChooseOnMap));
    await settleAdmin(tester);

    expect(
      tester.getSize(find.byType(KezinDesktopLocationPicker)).width,
      KezinSize.productPanelWidth,
    );
  });

  group('pickers open as an overlay above the content', () {
    const locale = Locale('ru');
    final l10n = placesL10n(locale);

    /// Taps [trigger] and checks that the choices appear outside the form's
    /// scroll view, and that nothing of the form moved.
    Future<void> expectOverlay(
      WidgetTester tester, {
      required Finder trigger,
      required Finder choice,
    }) async {
      final scroll = find.byType(SingleChildScrollView).first;
      final anchor = find.text(l10n.placeFormSectionLocation);
      await tester.ensureVisible(trigger);
      await tester.pump();
      final before = tester.getTopLeft(anchor);
      final heightBefore = tester.getSize(scroll);
      expect(choice, findsNothing);

      await tester.tap(trigger);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(choice, findsWidgets, reason: 'the picker opened');
      final form = tester.renderObject(scroll);
      for (final element in choice.evaluate()) {
        var parent = element.renderObject?.parent;
        while (parent != null) {
          expect(
            parent,
            isNot(same(form)),
            reason: 'the choices are drawn in an overlay, not in the form',
          );
          parent = parent.parent;
        }
      }
      expect(tester.getTopLeft(anchor), before, reason: 'content stays put');
      expect(tester.getSize(scroll), heightBefore);
    }

    testWidgets('the subtype choices', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);

      await expectOverlay(
        tester,
        trigger: _selects.first,
        choice: find.text(l10n.placeSubtypeLake),
      );
    });

    testWidgets('the district choices', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);

      await expectOverlay(
        tester,
        trigger: _selects.last,
        choice: find.text('Medeusky'),
      );
    });

    testWidgets('the event category choices', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);

      await expectOverlay(
        tester,
        trigger: find.text(l10n.placeFormCategoriesAdd),
        choice: find.text('Board games'),
      );
    });

    testWidgets('the map point search', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);

      await expectOverlay(
        tester,
        trigger: buttonLabeled(l10n.placeFormChooseOnMap),
        choice: find.text(l10n.placeFormPickerTitle),
      );
    });

    testWidgets('the season date and the opening time', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: locale);
      await expectOverlay(
        tester,
        trigger: find
            .descendant(
              of: find.byType(KezinDateField).first,
              matching: find.byType(KezinIconButton),
            )
            .first,
        choice: find.text(l10n.placeFormPickerConfirm),
      );
    });
  });
}
