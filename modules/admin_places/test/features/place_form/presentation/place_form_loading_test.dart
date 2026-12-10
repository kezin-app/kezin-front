import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// The loading-button rule on the place form: Save and "Information is still
/// correct" show the progress of their request on their own button and
/// nowhere else. The photo upload is pinned in `place_photos_ui_test.dart`.
const _locale = Locale('ru');
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

void main() {
  final l10n = placesL10n(_locale);

  for (final failWith in [null, _failure]) {
    final outcome = failWith == null ? 'succeeds' : 'fails';

    testWidgets('Save of an existing place loads while it $outcome', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.lakeId,
        locale: _locale,
      );
      await tester.ensureVisible(buttonLabeled(l10n.placeFormSave));

      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabeled(l10n.placeFormSave),
        operation: PlaceOps.update,
        failWith: failWith,
      );
    });

    testWidgets('Save of a new place loads while it $outcome', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);
      await fillNewNaturePlace(tester, l10n);
      await tester.ensureVisible(buttonLabeled(l10n.placeFormSave));

      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabeled(l10n.placeFormSave),
        operation: PlaceOps.create,
        failWith: failWith,
      );
    });

    testWidgets('"Information is still correct" loads while it $outcome', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.superAdmin);
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.kokTobeId,
        locale: _locale,
      );
      await tester.ensureVisible(buttonLabeled(l10n.placeFormConfirm));

      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabeled(l10n.placeFormConfirm),
        // Confirming reads the place first, then saves it with the date.
        operation: PlaceOps.get,
        failWith: failWith,
      );
    });
  }
}
