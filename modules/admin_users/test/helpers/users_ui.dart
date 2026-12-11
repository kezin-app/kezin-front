import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_users/admin_users.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The localizations of the module for [locale], as the screen resolves them.
AdminUsersLocalizations usersL10n(Locale locale) =>
    lookupAdminUsersLocalizations(locale);

/// The locales the role and status matrices run in besides English.
const Locale ruLocale = Locale('ru');

/// The staff member of [role] is signed in on every admin module's fakes.
Future<AdminFakeEnvironment> startUsersEnvironment(AdminStaffRole role) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  return environment;
}

/// A button (any `KezinButton`) by its label; stays findable while it shows
/// its loading state because it reads the widget, not the painted text.
Finder buttonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
  description: 'KezinButton "$label"',
);

/// A button by its semantic label (the row buttons name their row).
Finder buttonNamed(String semanticLabel) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.semanticLabel == semanticLabel,
  description: 'KezinButton named "$semanticLabel"',
);

/// A link of the section navigation by its label.
Finder sectionLink(String label) => find.descendant(
  of: find.byType(KezinSectionNavigation),
  matching: find.text(label),
);

/// The row menu named [semanticLabel] while it offers [action]: the items
/// are read from the widget, so the menu need not be open.
Finder rowMenuWith(String semanticLabel, String action) =>
    find.byWidgetPredicate(
      (widget) =>
          widget is KezinTableRowMenu &&
          widget.semanticLabel == semanticLabel &&
          widget.items.any((item) => item.label == action),
      description: 'KezinTableRowMenu "$semanticLabel" with "$action"',
    );

/// The dialog that is open, whatever its result type.
Finder get openDialog => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString().startsWith('KezinDialog<'),
  description: 'KezinDialog',
);

/// A button inside the open dialog.
Finder dialogButton(String label) =>
    find.descendant(of: openDialog, matching: buttonLabelled(label));

/// The text fields of the open dialog, in order.
Finder get dialogFields =>
    find.descendant(of: openDialog, matching: find.byType(TextField));

/// Types a reason into the reason area of the open dialog.
Future<void> enterReason(
  WidgetTester tester, [
  String reason = 'Reviewed with the founder on file',
]) async {
  await tester.enterText(dialogFields.first, reason);
  await tester.pump();
}

/// Taps [target] and lets the fakes answer.
Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
  await settleAdmin(tester);
}

/// The route's opened admin paths, for "opens X" expectations.
List<String> openedPathsOf(AdminTestRouter router) => router.openedPaths;

/// The skeleton rows a table shows while it loads without rows.
Finder get tableSkeletonRows => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'KezinTableSkeletonRow',
  description: 'table skeleton rows',
);

/// Lets the route build and the screen start its first request, without
/// letting any fake answer (a held operation stays held).
Future<void> pumpFirstFrames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}
