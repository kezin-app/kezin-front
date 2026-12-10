import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:design_system/design_system.dart';
// The skeleton row of the table is not exported; a test-only reach.
// ignore: implementation_imports
import 'package:design_system/src/desktop/data/internal/kezin_table_skeleton_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Whether [widget] is a design-system action that is in its loading state.
bool isLoadingAction(Widget widget) => switch (widget) {
  KezinButton(:final loading) => loading,
  KezinIconButton(:final loading) => loading,
  KezinSplitButton(:final loading) => loading,
  _ => false,
};

/// Every design-system action that shows its loading state.
Finder findLoadingActions() => find.byWidgetPredicate(isLoadingAction);

/// The progress widgets a screen could show next to (and so duplicate) the
/// loading state of a button: bars, spinners, skeletons and the loading
/// rows of a table.
Finder findProgressWidgets() => find.byWidgetPredicate(
  (widget) =>
      widget is ProgressIndicator ||
      widget is KezinProgress ||
      widget is KezinSkeleton ||
      widget is KezinSkeletonBone ||
      // The loading rows of a table are internal to the design system.
      widget is KezinTableSkeletonRow,
);

int _progressOutside(Finder button) {
  final inside = find
      .descendant(of: button, matching: findProgressWidgets())
      .evaluate()
      .toSet();
  return findProgressWidgets()
      .evaluate()
      .where((element) => !inside.contains(element))
      .length;
}

/// The default wait for a released call to reach the screen. Timed pumps: a
/// snackbar never lets `pumpAndSettle` finish.
Future<void> settleAdmin(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pins the project rule "the progress of an action shows as the loading
/// state of the button that started it, and nowhere else".
///
/// Holds [operation] of the seeded fake, taps [button] and checks, while the
/// request is in flight, that:
/// - one request was sent;
/// - [button], and no other action, shows the loading state: the label is
///   kept in layout but hidden, the spinner is in its place and the size
///   did not change;
/// - no bar, spinner, skeleton or overlay appeared anywhere else;
/// - a second tap sends no second request.
///
/// Then lets the call answer (failing with [failWith] when given) and
/// checks that the button, if it is still on the screen, is back to normal.
///
/// [button] must find exactly one `KezinButton`, `KezinIconButton` or
/// `KezinSplitButton`, before and during the request.
Future<void> expectActionLoadsOnItsButton(
  WidgetTester tester, {
  required Finder button,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
  Future<void> Function(WidgetTester tester) settle = settleAdmin,
}) async {
  final calls = FakeCallControl.instance;
  expect(button, findsOneWidget, reason: 'the action button of $operation');
  expect(
    isLoadingAction(tester.widget(button)),
    isFalse,
    reason: 'the button is idle before the tap',
  );
  final sizeBefore = tester.getSize(button);
  final progressBefore = _progressOutside(button);
  final routesBefore = find.byType(ModalBarrier).evaluate().length;
  final sentBefore = calls.calls(operation);

  calls.hold(operation);
  if (failWith != null) {
    calls.failNext(
      operation,
      statusCode: failWith.statusCode,
      errorCode: failWith.errorCode,
    );
  }
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));

  expect(
    calls.calls(operation),
    sentBefore + 1,
    reason: 'the tap sends one $operation request',
  );
  expect(button, findsOneWidget, reason: 'the button stays while loading');
  expect(
    isLoadingAction(tester.widget(button)),
    isTrue,
    reason: 'the button that started $operation shows the loading state',
  );
  expect(
    find.descendant(
      of: button,
      matching: find.byType(CircularProgressIndicator),
    ),
    findsOneWidget,
    reason: 'the spinner takes the place of the label',
  );
  expect(
    tester.getSize(button),
    sizeBefore,
    reason: 'the button keeps its size while loading',
  );
  expect(
    findLoadingActions(),
    findsOneWidget,
    reason: 'no other button shows the loading state for $operation',
  );
  expect(
    _progressOutside(button),
    progressBefore,
    reason: 'no separate progress indicator appears for $operation',
  );
  expect(
    find.byType(ModalBarrier).evaluate().length,
    routesBefore,
    reason: 'no overlay appears for $operation',
  );

  await tester.tap(button, warnIfMissed: false);
  await tester.pump();
  expect(
    calls.calls(operation),
    sentBefore + 1,
    reason: 'a second tap while loading sends no second request',
  );

  calls.release(operation);
  await settle(tester);
  if (button.evaluate().length == 1) {
    expect(
      isLoadingAction(tester.widget(button)),
      isFalse,
      reason:
          'the button returns to normal after '
          '${failWith == null ? 'success' : 'failure'}',
    );
  }
  expect(
    findLoadingActions(),
    findsNothing,
    reason: 'nothing keeps loading after $operation answered',
  );
}
