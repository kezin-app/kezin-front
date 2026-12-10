import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// The loading-button rule on the place list (project rule "Design": the
/// progress of an action is the loading state of the button that started it,
/// and nowhere else), for every action that sends a request: the Archive and
/// Restore buttons of the dialog, Refresh and the retry of a failed load.
const _locale = Locale('ru');
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
const _reason = 'Closed for repair';

void main() {
  final l10n = placesL10n(_locale);

  Future<void> openDialog(
    WidgetTester tester, {
    required String semanticLabel,
  }) async {
    await tapVisible(tester, buttonSemantic(semanticLabel));
    await settleAdmin(tester);
    await enterDialogReason(tester, _reason);
  }

  for (final failWith in [null, _failure]) {
    final outcome = failWith == null ? 'succeeds' : 'fails';

    testWidgets('the Archive button of the dialog loads while it $outcome', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);
      await openDialog(
        tester,
        semanticLabel: l10n.placesArchiveSemantics(SeededPlaces.lake),
      );

      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.placesArchive),
        operation: PlaceOps.archive,
        failWith: failWith,
      );
    });

    testWidgets('the Restore button of the dialog loads while it $outcome', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceList(tester, locale: _locale);
      await openDialog(
        tester,
        semanticLabel: l10n.placesRestoreSemantics(SeededPlaces.arena),
      );

      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.placesRestore),
        operation: PlaceOps.restore,
        failWith: failWith,
      );
    });

    testWidgets('the Refresh button loads while the list reload $outcome', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.support);
      await pumpPlaceList(tester, locale: _locale);

      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabeled(l10n.placesRefresh),
        operation: PlaceOps.list,
        failWith: failWith,
      );
    });
  }

  // The retry action of `KezinTableMessage` is drawn by the design system and
  // has no loading state, and the table swaps the message for skeleton rows
  // while the retry runs, so the button that started it disappears.
  group(
    'the Retry button of the error state',
    skip:
        'the table error action has no loading state: needs '
        'modules/design_system KezinTableMessage change',
    () {
      testWidgets('loads while it reloads', (tester) async {
        await startPlacesEnvironment(AdminStaffRole.moderator);
        FakeCallControl.instance.failNext(PlaceOps.list);
        await pumpPlaceList(tester, locale: _locale);

        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabeled(l10n.placesRetry),
          operation: PlaceOps.list,
        );
      });
    },
  );
}
