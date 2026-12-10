import 'package:client_test_support/src/client_app/client_app_pump.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bottom bar item labelled [label].
Finder mainTabItem(String label) =>
    find.widgetWithText(KezinNavigationItem, label);

/// Every item of the bottom bar, left to right.
Finder get mainTabItems => find.byType(KezinNavigationItem);

/// The ⊕ action of the bottom bar.
Finder get createAction => find.byType(KezinCreateDestination);

/// Taps [target] on its upper part. The debug build of the app floats an
/// "Open Talker" button over the bottom end of the bar; a person taps the icon,
/// not that corner, so the tap goes to the icon row.
Future<void> tapOnIcon(WidgetTester tester, Finder target) async {
  final box = tester.getRect(target);
  await tester.tapAt(Offset(box.center.dx, box.top + 12));
  await settleApp(tester);
}

/// Taps the tab labelled [label].
Future<void> tapMainTab(WidgetTester tester, String label) =>
    tapOnIcon(tester, mainTabItem(label));

/// Taps ⊕.
Future<void> tapCreate(WidgetTester tester) => tapOnIcon(tester, createAction);

/// Scrolls [target] into view and taps it, the way a person does with a
/// button below the fold.
Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settleApp(tester);
}
