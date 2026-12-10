import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// What the "checked on" information of a place decides on its form (BRQ-13
/// S6 step 2; BRQ-04 R14; D-13): confirmed in time, flagged as not confirmed
/// for 90 days, never confirmed; and the confirm action that moves the date
/// to today. Run in Russian, for every role.
const _locale = Locale('ru');

typedef _Status = ({
  String placeId,
  String label,
  bool flagged,
  bool neverConfirmed,
});

const _statuses = <_Status>[
  (
    placeId: SeededPlaces.lakeId,
    label: 'confirmed 20 days ago',
    flagged: false,
    neverConfirmed: false,
  ),
  (
    placeId: SeededPlaces.kokTobeId,
    label: 'confirmed 120 days ago',
    flagged: true,
    neverConfirmed: false,
  ),
  (
    placeId: SeededPlaces.medeuId,
    label: 'never confirmed',
    flagged: true,
    neverConfirmed: true,
  ),
  (
    placeId: SeededPlaces.loftId,
    label: 'a venue confirmed 95 days ago',
    flagged: true,
    neverConfirmed: false,
  ),
  (
    placeId: SeededPlaces.arenaId,
    label: 'an archived venue confirmed 200 days ago',
    flagged: true,
    neverConfirmed: false,
  ),
];

void main() {
  final l10n = placesL10n(_locale);

  for (final role in placesRoles) {
    testWidgets('the checked-on information is shown to ${role.name}', (
      tester,
    ) async {
      for (final status in _statuses) {
        await startPlacesEnvironment(role);
        await pumpPlaceForm(tester, placeId: status.placeId, locale: _locale);

        expect(
          find.text(l10n.placeNotConfirmed90Days),
          status.flagged ? findsOneWidget : findsNothing,
          reason: '${status.label}: the 90-day flag',
        );
        expect(
          find.text(l10n.placeNeverConfirmed),
          status.neverConfirmed ? findsOneWidget : findsNothing,
          reason: '${status.label}: never confirmed',
        );
        expect(
          find.textContaining(l10n.placeConfirmedOn('').trim()),
          status.neverConfirmed ? findsNothing : findsOneWidget,
          reason: '${status.label}: the date',
        );
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  for (final role in placesCuratingRoles) {
    testWidgets('${role.name} confirms the information and the flag goes', (
      tester,
    ) async {
      await startPlacesEnvironment(role);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.kokTobeId,
        locale: _locale,
      );
      expect(find.text(l10n.placeNotConfirmed90Days), findsOneWidget);
      final before = seededPlaceCatalog.byId(SeededPlaces.kokTobeId);

      await tester.ensureVisible(buttonLabeled(l10n.placeFormConfirm));
      await tester.tap(buttonLabeled(l10n.placeFormConfirm));
      await settleAdmin(tester);

      expect(find.text(l10n.placeFormConfirmed), findsOneWidget);
      expect(find.text(l10n.placeNotConfirmed90Days), findsNothing);
      final after = seededPlaceCatalog.byId(SeededPlaces.kokTobeId);
      expect(after?.checkedAt, seededPlaceCatalog.today);
      expect(after?.checkedAt, isNot(before?.checkedAt));
      // Nothing else of the place changed with the confirmation.
      expect(after?.names.ru, before?.names.ru);
      expect(after?.address, before?.address);
    });
  }

  testWidgets('a failed confirmation keeps the date and says why', (
    tester,
  ) async {
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceForm(
      tester,
      placeId: SeededPlaces.kokTobeId,
      locale: _locale,
    );
    FakeCallControl.instance.failNext(PlaceOps.update);

    await tester.ensureVisible(buttonLabeled(l10n.placeFormConfirm));
    await tester.tap(buttonLabeled(l10n.placeFormConfirm));
    await settleAdmin(tester);

    expect(find.text(l10n.placeFormConfirmErrorTitle), findsOneWidget);
    expect(find.text(l10n.placeNotConfirmed90Days), findsOneWidget);
    expect(find.text(l10n.placeFormConfirmed), findsNothing);
  });

  testWidgets('saving new hours moves the confirmation date to today', (
    tester,
  ) async {
    // BRQ-13 S6 step 2: the server stores the date with every hours change.
    await startPlacesEnvironment(AdminStaffRole.admin);
    await pumpPlaceList(tester, locale: _locale);
    await tapVisible(
      tester,
      buttonSemantic(l10n.placesEditSemantics(SeededPlaces.loft)),
    );
    await settleAdmin(tester);
    expect(find.text(l10n.placeNotConfirmed90Days), findsOneWidget);

    await tester.ensureVisible(
      find.bySemanticsLabel(
        l10n.placeFormRemoveInterval(l10n.placeWeekdayMonday),
      ),
    );
    await tester.tap(
      find.bySemanticsLabel(
        l10n.placeFormRemoveInterval(l10n.placeWeekdayMonday),
      ),
    );
    await tester.pump();
    await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
    await settleAdmin(tester);

    expect(
      seededPlaceCatalog.byId(SeededPlaces.loftId)?.checkedAt,
      seededPlaceCatalog.today,
    );
    expect(find.text(l10n.placeFormSaved), findsOneWidget);
  });
}
