import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_invitation_files.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_police_reports.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The four staff roles of the Web Admin (BRQ-13 4.2, R11).
const List<AdminStaffRole> allRoles = AdminStaffRole.values;

/// The roles that work cases and apply actions: Admin (everything),
/// Moderator (cases and actions); Support is read-only (BRQ-13 4.2, R11).
const Set<AdminStaffRole> actingRoles = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

/// The languages the screens are pumped in.
const List<Locale> languages = [Locale('en'), Locale('ru'), Locale('kk')];

/// A tall content area: the case page scrolls, so a test that taps a button
/// down the page needs it on screen.
const Size tallContent = Size(1016, 3600);

AdminModerationLocalizations l10nOf(Locale locale) =>
    lookupAdminModerationLocalizations(locale);

/// A design-system button with [label].
Finder buttonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
  description: 'KezinButton "$label"',
);

/// The back action above the title of a page opened from another one.
Finder backAction(Locale locale) => find.descendant(
  of: find.byType(KezinAdminPageHeader),
  matching: find.text(lookupSharedLocalizations(locale).adminPageBack),
);

/// The button of the open dialog with [label].
Finder dialogButton(String label) =>
    find.descendant(of: openDialog(), matching: buttonLabelled(label));

/// The open dialog, whatever its result type.
Finder openDialog() => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString().startsWith('KezinDialog<'),
  description: 'a KezinDialog',
);

/// Case ids of the fake seed (`FakeReportSeed`).
abstract final class SeededCase {
  /// Report on an event, S1, received, overdue, unassigned, no reply.
  static const report = 'case-C-2026-0412';

  /// Report on a user, S2, triaged, assigned to the moderator, with an
  /// active interim "profile photo hidden" action.
  static const triaged = 'case-C-2026-0431';

  /// Guest complaint, received, with the guest's e-mail.
  static const guest = 'case-C-2026-0440';

  /// Objection to an automated decision (appeal kind), assigned to the admin.
  static const objection = 'case-C-2026-0441';

  /// Pre-publication review, under review (pilot).
  static const reviewPilot = 'case-C-2026-0445';

  /// Pre-publication review of a two-person event: always reviewed.
  static const reviewAlways = 'case-C-2026-0446';

  /// Pre-publication review auto-approved after 24 hours and flagged.
  static const reviewFlagged = 'case-C-2026-0447';

  /// Staff case on an avatar, S2, assigned to the admin.
  static const staff = 'case-C-2026-0450';

  /// Appeal of a moderation decision of the admin.
  static const appealDecision = 'case-C-2026-0451';

  /// Appeal of the signed-in moderator's own S1 decision, filed an hour ago.
  static const appealOwn = 'case-C-2026-0452';

  /// Appeal of a case reply.
  static const appealReply = 'case-C-2026-0453';

  /// Suspected minor with the 7-day age check running.
  static const agePending = 'case-C-2026-0490';

  /// Suspected minor whose age check expired.
  static const ageExpired = 'case-C-2026-0491';

  /// A member of the case group `group-1` (4 reports on one target).
  static const groupMember = 'case-group-1-1';

  /// A member of the invitation file `file-1`.
  static const fileMember = 'case-file-1-1';
}

/// Starts the admin modules on the seeded fakes with [role] signed in.
Future<AdminFakeEnvironment> startAs(AdminStaffRole role) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  return environment;
}

Future<AdminTestRouter> _pump(
  WidgetTester tester,
  String path, {
  required Locale locale,
  required Size size,
}) => pumpAdminRoutes(
  tester,
  routes: adminModerationRoutes,
  path: path,
  locale: locale,
  size: size,
);

/// Opens the case [caseId] through the real routes and lets the fakes
/// answer.
Future<AdminTestRouter> openCase(
  WidgetTester tester,
  String caseId, {
  Locale locale = const Locale('en'),
  Size size = adminContentSize,
  bool settle = true,
}) async {
  final router = await _pump(
    tester,
    AdminModerationPaths.caseOf(caseId),
    locale: locale,
    size: size,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

Future<AdminTestRouter> openFile(
  WidgetTester tester,
  String groupId, {
  Locale locale = const Locale('en'),
  Size size = adminContentSize,
  bool settle = true,
}) async {
  final router = await _pump(
    tester,
    AdminModerationNavigationPaths.fileOf(groupId),
    locale: locale,
    size: size,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

Future<AdminTestRouter> openGroup(
  WidgetTester tester,
  String groupId, {
  Locale locale = const Locale('en'),
  Size size = adminContentSize,
  bool settle = true,
}) async {
  final router = await _pump(
    tester,
    AdminModerationNavigationPaths.groupOf(groupId),
    locale: locale,
    size: size,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

/// The stores the fake case server reads, to put a case in a state no seed
/// has.
abstract final class Seeding {
  static FakeCaseTriage get triage => sl<FakeCaseTriage>();
  static FakeCaseActions get actions => sl<FakeCaseActions>();
  static FakeCaseReplies get replies => sl<FakeCaseReplies>();
  static FakePoliceReports get police => sl<FakePoliceReports>();
  static FakeInvitationFiles get files => sl<FakeInvitationFiles>();
}

/// Opens the "Change assignee" menu of the case page.
Future<void> openAssigneeMenu(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  await tapVisible(
    tester,
    buttonLabelled(l10nOf(locale).caseChangeAssignee),
  );
  await settleAdmin(tester);
}

/// Taps [finder] after scrolling it into view.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Chooses [option] in the select [field].
Future<void> choose(WidgetTester tester, Finder field, String option) async {
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.tap(
    find.descendant(of: field, matching: find.byType(Text)).last,
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.ensureVisible(find.text(option).last);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text(option).last);
  await tester.pump(const Duration(milliseconds: 500));
}

Finder selectField(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinSelectField && widget.label == label,
  description: 'KezinSelectField "$label"',
);

/// The text input of the open dialog that is the [index]th text area.
Finder dialogTextArea(int index) => find
    .descendant(
      of: find.descendant(
        of: openDialog(),
        matching: find.byType(KezinTextArea),
      ),
      matching: find.byType(EditableText),
    )
    .at(index);

bool isDisabled(WidgetTester tester, Finder button) =>
    (tester.widget(button) as KezinButton).onPressed == null;

/// Longer than `settleAdmin`: the fakes of a decision read the case again
/// (300 ms each) before they answer, and the page reloads after it.
Future<void> settleSlow(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// `expectActionLoadsOnItsButton` with the longer settle, and a last wait so
/// no reload of the page is still running when the test ends.
Future<void> expectLoads(
  WidgetTester tester, {
  required Finder button,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
}) async {
  await expectActionLoadsOnItsButton(
    tester,
    button: button,
    operation: operation,
    failWith: failWith,
    settle: settleSlow,
  );
  await settleSlow(tester);
}

/// Chooses [item] of the "Change assignee" menu and checks that the request
/// runs on the menu's button and nowhere else: it shows the loading state
/// at the same size, no other button does, and a tap while it runs sends
/// nothing. Then lets the call answer (failing with [failWith] when given).
Future<void> expectAssigneeChoiceLoads(
  WidgetTester tester, {
  required String item,
  required String operation,
  ({int statusCode, String errorCode})? failWith,
}) async {
  final calls = FakeCallControl.instance;
  final button = buttonLabelled(l10nOf(const Locale('en')).caseChangeAssignee);
  final sizeBefore = tester.getSize(button);
  final sentBefore = calls.calls(operation);
  await openAssigneeMenu(tester);
  calls.hold(operation);
  if (failWith != null) {
    calls.failNext(
      operation,
      statusCode: failWith.statusCode,
      errorCode: failWith.errorCode,
    );
  }
  await tester.tap(find.text(item));
  // The menu closes before the request starts.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(calls.calls(operation), sentBefore + 1);
  expect(find.text(item), findsNothing);
  expect(isLoadingAction(tester.widget(button)), isTrue);
  expect(findLoadingActions(), findsOneWidget);
  expect(tester.getSize(button), sizeBefore);
  await tester.tap(button, warnIfMissed: false);
  await tester.pump();
  expect(calls.calls(operation), sentBefore + 1);

  calls.release(operation);
  await settleSlow(tester);
  expect(findLoadingActions(), findsNothing);
}
