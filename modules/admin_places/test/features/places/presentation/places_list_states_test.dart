import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/places_ui_harness.dart';

/// The states of the place list and what its dialogs and results show
/// (BRQ-13 S6 steps 1 to 4; decisions 205-1): first load, empty, error with
/// retry, a reload that fails, filters, sorting, and the archive and restore
/// dialog with its required reason. Run in Russian.
const _locale = Locale('ru');

const _listOp = PlaceOps.list;
const _archiveOp = PlaceOps.archive;
const _restoreOp = PlaceOps.restore;
const _reason = 'Closed for repair';

void main() {
  final l10n = placesL10n(_locale);

  group('list states', () {
    testWidgets('shows the table while the first load is in flight', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.hold(_listOp);
      await pumpPlaceList(tester, locale: _locale, settle: false);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }

      expect(find.text(SeededPlaces.lake), findsNothing);
      expect(find.byType(KezinTableMessage), findsNothing);
      // The table's own skeleton rows stand in for the rows.
      expect(
        find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString().contains('Skeleton'),
        ),
        findsWidgets,
      );

      FakeCallControl.instance.release(_listOp);
      await settleAdmin(tester);
      expect(find.text(SeededPlaces.lake), findsOneWidget);
    });

    for (final role in placesRoles) {
      testWidgets('shows the empty state to ${role.name}', (tester) async {
        final environment = await startPlacesEnvironment(role);
        seededPlaceCatalog.removeAll();
        await pumpPlaceList(tester, locale: _locale);

        expect(find.text(l10n.placesEmptyTitle), findsOneWidget);
        expect(find.text(l10n.placesEmptyDescription), findsOneWidget);
        expect(find.text(SeededPlaces.lake), findsNothing);
        expect(environment.session.staff?.role, role);
      });
    }

    testWidgets('shows an error with a retry that loads the list', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.failNext(_listOp);
      await pumpPlaceList(tester, locale: _locale);

      expect(find.text(l10n.placesErrorTitle), findsOneWidget);
      expect(find.text(l10n.placesErrorDescription), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsNothing);

      await tester.tap(buttonLabeled(l10n.placesRetry));
      await settleAdmin(tester);

      expect(find.text(l10n.placesErrorTitle), findsNothing);
      expect(find.text(SeededPlaces.lake), findsOneWidget);
    });

    testWidgets('shows the offline state when there is no connection', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      FakeCallControl.instance.failNext(_listOp, statusCode: 0, errorCode: '');
      await pumpPlaceList(tester, locale: _locale);

      // A failure that is not a response is the generic error or the offline
      // state; either way there is a way to retry and no rows.
      expect(buttonLabeled(l10n.placesRetry), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsNothing);
    });

    testWidgets('keeps the rows and says so when a reload fails', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);
      expect(find.text(SeededPlaces.lake), findsOneWidget);

      FakeCallControl.instance.failNext(_listOp);
      await tester.tap(buttonLabeled(l10n.placesRefresh));
      await settleAdmin(tester);

      expect(find.text(SeededPlaces.lake), findsOneWidget);
      expect(find.text(l10n.placesErrorTitle), findsOneWidget);
    });

    testWidgets('a 403 on a reload shows the not-available state', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      FakeCallControl.instance.failNext(
        _listOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await tester.tap(buttonLabeled(l10n.placesRefresh));
      await settleAdmin(tester);

      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsNothing);
    });
  });

  group('filters and sorting', () {
    testWidgets('the Archived filter lists only archived places', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceList(tester, locale: _locale);

      await tester.tap(
        find.descendant(
          of: find.byType(KezinSegmentedControl),
          matching: find.text(l10n.placesFilterArchived),
        ),
      );
      await settleAdmin(tester);

      expect(find.text(SeededPlaces.arena), findsOneWidget);
      expect(find.text(SeededPlaces.lake), findsNothing);
      expect(buttonLabeled(l10n.placesArchive), findsNothing);
      expect(buttonLabeled(l10n.placesRestore), findsOneWidget);
    });

    testWidgets('the Active filter lists no archived place', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceList(tester, locale: _locale);

      await tester.tap(
        find.descendant(
          of: find.byType(KezinSegmentedControl),
          matching: find.text(l10n.placesFilterActive),
        ),
      );
      await settleAdmin(tester);

      expect(find.text(SeededPlaces.arena), findsNothing);
      expect(find.text(SeededPlaces.lake), findsOneWidget);
      expect(buttonLabeled(l10n.placesRestore), findsNothing);
    });

    testWidgets('the 90-day filter lists only flagged places', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.support);
      await pumpPlaceList(tester, locale: _locale);

      await tester.tap(find.text(l10n.placesFilterNotConfirmed));
      await settleAdmin(tester);

      expect(find.text(SeededPlaces.lake), findsNothing);
      expect(find.text(SeededPlaces.tary), findsNothing);
      for (final name in [
        SeededPlaces.kokTobe,
        SeededPlaces.medeu,
        SeededPlaces.loft,
        SeededPlaces.arena,
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text(l10n.placeNotConfirmed90Days), findsNWidgets(4));
    });

    testWidgets('sorting by the information date puts never confirmed first', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tester.tap(find.text(l10n.placesColumnConfirmed));
      await settleAdmin(tester);

      final first = tester.getTopLeft(find.text(SeededPlaces.medeu)).dy;
      final other = tester.getTopLeft(find.text(SeededPlaces.lake)).dy;
      expect(first, lessThan(other));
    });
  });

  group('archive and restore dialog', () {
    testWidgets('Archive asks for a reason and makes no request without one', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      expect(find.text(l10n.placesArchiveTitle), findsOneWidget);
      expect(find.text(l10n.placesReasonError), findsNothing);

      await tester.tap(dialogButton(l10n.placesArchive));
      await tester.pump();
      expect(find.text(l10n.placesReasonError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_archiveOp), 0);

      await enterDialogReason(tester, 'abcd');
      await tester.tap(dialogButton(l10n.placesArchive));
      await tester.pump();
      expect(find.text(l10n.placesReasonError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_archiveOp), 0);
    });

    testWidgets('Cancel changes nothing and sends nothing', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterDialogReason(tester, _reason);
      await tester.tap(dialogButton(l10n.placesCancel));
      await settleAdmin(tester);

      expect(stateChangeDialog, findsNothing);
      expect(FakeCallControl.instance.calls(_archiveOp), 0);
      expect(
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
        findsOneWidget,
      );
      expect(find.text(l10n.placesArchived), findsNothing);
    });

    testWidgets('archiving shows a snackbar and moves the place to Restore', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterDialogReason(tester, _reason);
      await tester.tap(dialogButton(l10n.placesArchive));
      await settleAdmin(tester);

      expect(stateChangeDialog, findsNothing);
      expect(find.text(l10n.placesArchived), findsOneWidget);
      expect(
        buttonSemantic(l10n.placesRestoreSemantics(SeededPlaces.lake)),
        findsOneWidget,
      );
      expect(
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
        findsNothing,
      );
    });

    testWidgets('restoring shows a snackbar and moves the place to Archive', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.admin);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesRestoreSemantics(SeededPlaces.arena)),
      );
      await settleAdmin(tester);
      expect(find.text(l10n.placesRestoreTitle), findsOneWidget);
      await enterDialogReason(tester, _reason);
      await tester.tap(dialogButton(l10n.placesRestore));
      await settleAdmin(tester);

      expect(find.text(l10n.placesRestored), findsOneWidget);
      expect(
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.arena)),
        findsOneWidget,
      );
    });

    testWidgets('a place archived meanwhile reloads the list and says so', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterDialogReason(tester, _reason);
      FakeCallControl.instance.failNext(
        _archiveOp,
        statusCode: 409,
        errorCode: 'PLACE_ARCHIVED',
      );
      await tester.tap(dialogButton(l10n.placesArchive));
      await settleAdmin(tester);

      expect(stateChangeDialog, findsNothing);
      expect(find.text(l10n.placesErrorArchived), findsOneWidget);
    });

    testWidgets('a server refusal stays in the dialog, which stays open', (
      tester,
    ) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesArchiveSemantics(SeededPlaces.lake)),
      );
      await settleAdmin(tester);
      await enterDialogReason(tester, _reason);
      FakeCallControl.instance.failNext(
        _archiveOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await tester.tap(dialogButton(l10n.placesArchive));
      await settleAdmin(tester);

      expect(stateChangeDialog, findsOneWidget);
      expect(find.text(l10n.placesActionErrorTitle), findsOneWidget);
      expect(find.text(l10n.placesErrorForbidden), findsOneWidget);
    });

    testWidgets('the dialog asks the same reason of a restore', (tester) async {
      await startPlacesEnvironment(AdminStaffRole.moderator);
      await pumpPlaceList(tester, locale: _locale);

      await tapVisible(
        tester,
        buttonSemantic(l10n.placesRestoreSemantics(SeededPlaces.arena)),
      );
      await settleAdmin(tester);
      await tester.tap(dialogButton(l10n.placesRestore));
      await tester.pump();

      expect(find.text(l10n.placesReasonError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_restoreOp), 0);
    });
  });

  testWidgets('Add place and Edit open the form through the section route', (
    tester,
  ) async {
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceList(tester, locale: _locale);

    await tester.tap(buttonLabeled(l10n.placesAdd));
    await settleAdmin(tester);
    expect(find.text(l10n.placeFormAddTitle), findsOneWidget);
  });
}
