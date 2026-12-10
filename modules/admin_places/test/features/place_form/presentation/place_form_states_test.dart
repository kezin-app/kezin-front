import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// The states of the place form and what its actions show (BRQ-13 S6 steps 1
/// to 4; decisions 205-2): first load, error with retry, a place that no
/// longer exists, the kind that decides the fields, validation of required
/// fields, a save that succeeds or is refused, and cancel. Run in Russian.
const _locale = Locale('ru');

void main() {
  final l10n = placesL10n(_locale);

  group('form states', () {
    testWidgets('shows a progress state while the place loads', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.hold(PlaceOps.get);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.lakeId,
        locale: _locale,
        settle: false,
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(find.byType(KezinProgress), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormSave), findsNothing);

      FakeCallControl.instance.release(PlaceOps.get);
      await settleAdmin(tester);
      expect(buttonLabeled(l10n.placeFormSave), findsOneWidget);
    });

    testWidgets('shows an error with a retry that opens the form', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.failNext(PlaceOps.get);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.lakeId,
        locale: _locale,
      );

      expect(find.text(l10n.placeFormLoadErrorTitle), findsOneWidget);
      expect(find.text(l10n.placesErrorDescription), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormSave), findsNothing);

      await tester.tap(buttonLabeled(l10n.placesRetry));
      await settleAdmin(tester);

      expect(find.text(l10n.placeFormLoadErrorTitle), findsNothing);
      expect(buttonLabeled(l10n.placeFormSave), findsOneWidget);
    });

    testWidgets('shows the choices failing as an error too', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(PlaceOps.cities);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);

      expect(find.text(l10n.placeFormLoadErrorTitle), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormSave), findsNothing);
    });

    testWidgets('a place that no longer exists says so and goes back', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'place-404', locale: _locale);

      expect(find.text(l10n.placesErrorNotFound), findsOneWidget);
      expect(find.text(l10n.placeFormMissingDescription), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormBack), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormSave), findsNothing);
    });
  });

  group('the kind of the place decides the fields', () {
    testWidgets('a new place is a nature place until the kind changes', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);

      expect(find.text(l10n.placeFormSectionAccess), findsOneWidget);
      expect(find.text(l10n.placeFormSectionHours), findsNothing);
      expect(find.text(l10n.placeFormPassRequired), findsOneWidget);
      expect(buttonLabeled(l10n.placeFormAddInterval), findsNothing);

      await tester.tap(find.text(l10n.placeKindVenue));
      await tester.pump();

      expect(find.text(l10n.placeFormSectionHours), findsOneWidget);
      expect(find.text(l10n.placeFormSectionAccess), findsNothing);
      expect(find.text(l10n.placeFormPassRequired), findsNothing);
      expect(buttonLabeled(l10n.placeFormAddInterval), findsNWidgets(7));
      expect(buttonLabeled(l10n.placeFormAddException), findsOneWidget);

      await tester.tap(find.text(l10n.placeKindNature));
      await tester.pump();

      expect(find.text(l10n.placeFormSectionAccess), findsOneWidget);
      expect(find.text(l10n.placeFormSectionHours), findsNothing);
    });

    testWidgets('consents and passes are checkboxes, never switches', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);

      expect(find.byType(KezinCheckbox), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('a venue shows the seven days and an exception on demand', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.taryId,
        locale: _locale,
      );

      for (final day in [
        l10n.placeWeekdayMonday,
        l10n.placeWeekdayTuesday,
        l10n.placeWeekdayWednesday,
        l10n.placeWeekdayThursday,
        l10n.placeWeekdayFriday,
        l10n.placeWeekdaySaturday,
        l10n.placeWeekdaySunday,
      ]) {
        expect(find.text(day), findsOneWidget, reason: day);
      }
      expect(find.text(l10n.placeFormExceptionDate), findsNothing);

      await tapVisible(tester, buttonLabeled(l10n.placeFormAddException));
      await tester.pump();

      expect(find.byType(KezinDateField), findsWidgets);
      expect(find.text(l10n.placeFormRemoveException), findsWidgets);
    });
  });

  group('validation', () {
    testWidgets('saving an empty new place asks for what is missing', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await tester.pump();

      expect(find.text(l10n.placeFormSaveErrorTitle), findsOneWidget);
      expect(find.text(l10n.placeFormIssuesSummary), findsOneWidget);
      // The names of the three languages are one required field group, the
      // address another, the map point a third.
      expect(find.text(l10n.placeFormIssueRequired), findsNWidgets(2));
      expect(find.text(l10n.placeFormPointMissing), findsNothing);
      expect(FakeCallControl.instance.calls(PlaceOps.create), 0);
    });

    testWidgets('a name missing in one language is refused before a request', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);
      final name = l10n.placeFormName;
      await enterField(tester, trioLabel(name, l10n.placeFormLanguageRu), 'Н');
      await enterField(tester, trioLabel(name, l10n.placeFormLanguageEn), 'N');
      await chooseMapPoint(tester, l10n);

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await tester.pump();

      expect(find.text(l10n.placeFormIssuesSummary), findsOneWidget);
      expect(find.text(l10n.placeFormIssueRequired), findsOneWidget);
      expect(FakeCallControl.instance.calls(PlaceOps.create), 0);
    });

    testWidgets('a venue without opening hours is refused', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);
      await fillNewNaturePlace(tester, l10n);
      await tester.tap(find.text(l10n.placeKindVenue));
      await tester.pump();

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await tester.pump();

      expect(find.text(l10n.placeFormIssuesSummary), findsOneWidget);
      expect(find.text(l10n.placeFormIssueRequired), findsOneWidget);
      expect(FakeCallControl.instance.calls(PlaceOps.create), 0);
    });

    testWidgets('a Kazakh text without Russian is refused', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);
      await fillNewNaturePlace(tester, l10n);
      await enterField(
        tester,
        trioLabel(l10n.placeFormTips, l10n.placeFormLanguageKk),
        'Кеңес',
      );

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await tester.pump();

      expect(find.text(l10n.placeFormIssueRussianMissing), findsOneWidget);
      expect(FakeCallControl.instance.calls(PlaceOps.create), 0);
    });
  });

  group('save and cancel', () {
    testWidgets('a new place is saved, listed and announced', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);
      await tapVisible(tester, buttonLabeled(l10n.placesAdd));
      await settleAdmin(tester);
      await fillNewNaturePlace(tester, l10n);

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await settleAdmin(tester);

      expect(FakeCallControl.instance.calls(PlaceOps.create), 1);
      expect(find.text(l10n.placeFormSaved), findsOneWidget);
      expect(find.text(l10n.placesTitle), findsOneWidget);
      expect(find.text('Родник'), findsOneWidget);
    });

    testWidgets('an existing place is changed and the list shows it', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceList(tester, locale: _locale);
      await tapVisible(
        tester,
        buttonSemantic(l10n.placesEditSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterField(
        tester,
        trioLabel(l10n.placeFormName, l10n.placeFormLanguageRu),
        'Озеро Иссык',
      );

      await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
      await settleAdmin(tester);

      expect(find.text(l10n.placeFormSaved), findsOneWidget);
      expect(find.text('Озеро Иссык'), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsNothing);
    });

    testWidgets('Cancel leaves the form and changes nothing', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);
      await tapVisible(
        tester,
        buttonSemantic(l10n.placesEditSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterField(
        tester,
        trioLabel(l10n.placeFormName, l10n.placeFormLanguageRu),
        'Другое имя',
      );

      await tapVisible(tester, buttonLabeled(l10n.placesCancel));
      await settleAdmin(tester);

      expect(find.text(l10n.placesTitle), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsOneWidget);
      expect(find.text('Другое имя'), findsNothing);
      expect(FakeCallControl.instance.calls(PlaceOps.update), 0);
      expect(FakeCallControl.instance.calls(PlaceOps.create), 0);
      expect(find.text(l10n.placeFormSaved), findsNothing);
      expect(
        seededPlaceCatalog.byId(SeededPlaces.lakeId)?.names.ru,
        SeededPlaces.lake,
      );
    });

    testWidgets('Back leaves the form without saving', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.support);
      await pumpPlaceList(tester, locale: _locale);
      await tapVisible(
        tester,
        buttonSemantic(l10n.placesViewSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      expect(find.text(l10n.placeFormEditTitle), findsOneWidget);

      await tester.tap(buttonLabeled(l10n.placeFormBack));
      await settleAdmin(tester);

      expect(find.text(l10n.placesTitle), findsOneWidget);
      expect(FakeCallControl.instance.calls(PlaceOps.update), 0);
    });

    for (final (code, status, message) in <(String, int, String Function())>[
      ('PLACE_ARCHIVED', 409, () => l10n.placeFormErrorArchived),
      ('PLACE_HOURS_INVALID', 422, () => l10n.placeFormErrorHours),
      ('PLACE_KIND_FIELDS_INVALID', 422, () => l10n.placeFormErrorKindFields),
      ('CATALOG_ITEM_INVALID', 422, () => l10n.placeFormErrorCatalog),
      ('FORBIDDEN', 403, () => l10n.placesErrorForbidden),
      ('INTERNAL_ERROR', 500, () => l10n.placesError),
    ]) {
      testWidgets('the server refusing a save with $code is explained', (
        tester,
      ) async {
        await startPlacesEnvironment(AdminStaffRole.moderator);
        await pumpPlaceForm(
          tester,
          placeId: SeededPlaces.lakeId,
          locale: _locale,
        );
        FakeCallControl.instance.failNext(
          PlaceOps.update,
          statusCode: status,
          errorCode: code,
        );

        await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
        await settleAdmin(tester);

        expect(find.text(l10n.placeFormSaveErrorTitle), findsOneWidget);
        expect(find.text(message()), findsOneWidget);
        expect(find.text(l10n.placeFormSaved), findsNothing);
        // What was typed is still there.
        expect(buttonLabeled(l10n.placeFormSave), findsOneWidget);
      });
    }
  });
}
