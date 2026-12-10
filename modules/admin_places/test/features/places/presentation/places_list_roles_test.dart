import 'package:admin_places/admin_places.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/places_ui_harness.dart';

/// Which role sees what on the place list (BRQ-13 4.2, S6 steps 1 to 4, R11;
/// decisions 205-1: Support is read-only, Moderator, Admin and Super admin
/// curate). Run in Russian, the pilot's language.
const _locale = Locale('ru');

List<ShownWhen<AdminStaffRole>> _rules(AdminPlacesLocalizations l10n) => [
  ShownWhen(
    'the table of places',
    brq: 'BRQ-13 S6 step 1',
    when: placesRoles.toSet(),
    finder: () => find.bySemanticsLabel(l10n.placesTableLabel),
  ),
  ShownWhen(
    'the archive notice',
    brq: 'BRQ-13 S6 step 3; BRQ-04 A20',
    when: placesRoles.toSet(),
    finder: () => find.text(l10n.placesArchiveNotice),
  ),
  ShownWhen(
    'the state filter',
    brq: 'BRQ-13 S6 step 2',
    when: placesRoles.toSet(),
    finder: () => find.byType(KezinSegmentedControl),
  ),
  ShownWhen(
    'the 90-day filter',
    brq: 'BRQ-13 S6 step 2',
    when: placesRoles.toSet(),
    finder: () => find.text(l10n.placesFilterNotConfirmed),
  ),
  ShownWhen(
    'the Add place button',
    brq: 'BRQ-13 4.2, S6 step 1; R11',
    when: placesCuratingRoles,
    finder: () => buttonLabeled(l10n.placesAdd),
  ),
  ShownWhen(
    'the Edit button of a place',
    brq: 'BRQ-13 4.2, S6 step 1; R11',
    when: placesCuratingRoles,
    finder: () => buttonSemantic(l10n.placesEditSemantics(SeededPlaces.lake)),
  ),
  ShownWhen(
    'the read-only Open button of a place',
    brq: 'BRQ-13 4.2 (Support reads)',
    when: const {AdminStaffRole.support},
    finder: () => buttonSemantic(l10n.placesViewSemantics(SeededPlaces.lake)),
  ),
  ShownWhen(
    'the Archive button of an active place',
    brq: 'BRQ-13 4.2, S6 step 3; R11',
    when: placesCuratingRoles,
    finder: () =>
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
  ),
  ShownWhen(
    'the Restore button of an archived place',
    brq: 'BRQ-13 4.2, S6 step 3; R11',
    when: placesCuratingRoles,
    finder: () =>
        buttonSemantic(l10n.placesRestoreSemantics(SeededPlaces.arena)),
  ),
];

void main() {
  final l10n = placesL10n(_locale);
  for (final role in placesRoles) {
    testWidgets('${role.name} sees what its role allows on the list', (
      tester,
    ) async {
      await startPlacesEnvironment(role);
      await pumpPlaceList(tester, locale: _locale);

      expect(find.text(SeededPlaces.lake), findsOneWidget);
      expectShownWhen(_rules(l10n), role);
    });
  }

  testWidgets('Support sees no curating action on any row', (tester) async {
    await startPlacesEnvironment(AdminStaffRole.support);
    await pumpPlaceList(tester, locale: _locale);

    for (final label in [
      l10n.placesArchive,
      l10n.placesRestore,
      l10n.placesAdd,
    ]) {
      expect(buttonLabeled(label), findsNothing, reason: label);
    }
    expect(buttonLabeled(l10n.placesView), findsWidgets);
    expect(buttonLabeled(l10n.placesEdit), findsNothing);
  });

  for (final role in placesCuratingRoles) {
    testWidgets('${role.name} has an Edit button on every row', (tester) async {
      await startPlacesEnvironment(role);
      await pumpPlaceList(tester, locale: _locale);

      expect(buttonLabeled(l10n.placesEdit), findsNWidgets(8));
      expect(buttonLabeled(l10n.placesView), findsNothing);
    });
  }

  for (final role in placesRoles) {
    testWidgets(
      'a 403 on the list is the not-available state for ${role.name}',
      (tester) async {
        await startPlacesEnvironment(role);
        FakeCallControl.instance.failNext(
          'places.list',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        );
        await pumpPlaceList(tester, locale: _locale);

        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.text(SeededPlaces.lake), findsNothing);
        expect(find.bySemanticsLabel(l10n.placesTableLabel), findsNothing);
      },
    );
  }
}
