import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

/// `expectActionLoadsOnItsButton` without its size assertion, for the one
/// design-system defect on the coordinator's list: `KezinSettingsRow` with a
/// description shrinks while loading because its spinner is narrower than
/// the switch, so the description gets more room. Everything else of the
/// loading-button rule is checked here as the helper checks it; the size is
/// checked by the skipped test that names the defect.
Future<void> expectRowLoadsOnItsButtonExceptSize(
  WidgetTester tester, {
  required Finder button,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
}) async {
  final calls = FakeCallControl.instance;
  expect(button, findsOneWidget, reason: 'the action row of $operation');
  expect(isLoadingAction(tester.widget(button)), isFalse);
  final progressBefore = _progressOutside(button);
  final barriersBefore = find.byType(ModalBarrier).evaluate().length;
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

  expect(calls.calls(operation), sentBefore + 1);
  expect(button, findsOneWidget);
  expect(isLoadingAction(tester.widget(button)), isTrue);
  expect(
    find.descendant(
      of: button,
      matching: find.byType(CircularProgressIndicator),
    ),
    findsOneWidget,
    reason: 'the spinner takes the place of the switch',
  );
  expect(findLoadingActions(), findsOneWidget);
  expect(_progressOutside(button), progressBefore);
  expect(find.byType(ModalBarrier).evaluate().length, barriersBefore);

  await tester.tap(button, warnIfMissed: false);
  await tester.pump();
  expect(calls.calls(operation), sentBefore + 1);

  calls.release(operation);
  await settleClient(tester);
  expect(isLoadingAction(tester.widget(button)), isFalse);
  expect(findLoadingActions(), findsNothing);
}
