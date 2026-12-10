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

  // Retry in the error state starts the first load again: the error gives
  // way to the list's own loading state and then to the rows. It is not an
  // action with a result of its own, so the button rule does not apply.
  testWidgets('Retry of the error state sends one request and the list '
      'loads again', (tester) async {
    await startPlacesEnvironment(AdminStaffRole.moderator);
    FakeCallControl.instance.failNext(PlaceOps.list);
    await pumpPlaceList(tester, locale: _locale);
    final retry = buttonLabeled(l10n.placesRetry);
    expect(retry, findsOneWidget);
    final before = FakeCallControl.instance.calls(PlaceOps.list);

    FakeCallControl.instance.hold(PlaceOps.list);
    await tester.tap(retry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(FakeCallControl.instance.calls(PlaceOps.list), before + 1);
    expect(retry, findsNothing, reason: 'the error state gives way');
    expect(findProgressWidgets(), findsWidgets, reason: 'the list loads');

    FakeCallControl.instance.release(PlaceOps.list);
    await settleAdmin(tester);
    expect(retry, findsNothing);
    expect(findProgressWidgets(), findsNothing);
    expect(find.text(SeededPlaces.arena), findsWidgets);
  });
}
