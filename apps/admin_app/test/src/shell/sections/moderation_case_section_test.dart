import 'package:admin_app/src/shell/admin_sidebar.dart';
import 'package:admin_app/src/shell/main_navigation_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// The seeded fake answers after a short delay.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await ShellHarness.settle(tester);
}

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> openQueue(WidgetTester tester, AdminStaffRole role) async {
    await harness.pump(
      tester,
      initialPath: sectionPath(AdminSection.moderation),
      size: const Size(1280, 2400),
    );
    await harness.signIn(tester, role);
    await _wait(tester);
  }

  testWidgets('a queue row opens its case and Back returns to the queue', (
    tester,
  ) async {
    await openQueue(tester, AdminStaffRole.moderator);

    await tester.tap(find.text('C-2026-0412'));
    await _wait(tester);

    expect(find.text('Case C-2026-0412'), findsOneWidget);
    expect(find.text('Target as it was reported'), findsOneWidget);
    expect(find.text('Sunset yoga'), findsWidgets);
    expect(find.byType(KezinQueueTable), findsNothing);

    await tester.tap(find.text('Back'));
    await _wait(tester);

    expect(find.byType(KezinQueueTable), findsOneWidget);
    expect(find.text('Case C-2026-0412'), findsNothing);
  });

  testWidgets('opening a case keeps the one shell and its sidebar', (
    tester,
  ) async {
    await openQueue(tester, AdminStaffRole.moderator);
    expect(
      find.byType(MainNavigationScreen, skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.text('C-2026-0412'));
    await _wait(tester);

    // A second shell under the case would be a whole new page with its own
    // sidebar, instead of only the content area changing.
    expect(
      find.byType(MainNavigationScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(AdminSidebar, skipOffstage: false), findsOneWidget);
  });

  testWidgets('a case stays open while another section is shown', (
    tester,
  ) async {
    await openQueue(tester, AdminStaffRole.admin);
    await tester.tap(find.text('C-2026-0412'));
    await _wait(tester);
    expect(find.text('Case C-2026-0412'), findsOneWidget);

    await tester.tap(find.text('Places'));
    await _wait(tester);
    expect(
      find.text(
        'The catalog of popular places that Organizers pick for their '
        'events.',
      ),
      findsOneWidget,
    );
    expect(find.text('Case C-2026-0412'), findsNothing);

    // Back in the section, the case is still the screen on its stack, not
    // the queue.
    await tester.tap(find.text('Moderation'));
    await _wait(tester);
    expect(find.text('Case C-2026-0412'), findsOneWidget);
    expect(find.byType(KezinQueueTable), findsNothing);

    // Selecting the section already shown goes back to its first screen.
    await tester.tap(find.text('Moderation'));
    await _wait(tester);
    expect(find.byType(KezinQueueTable), findsOneWidget);
    expect(find.text('Case C-2026-0412'), findsNothing);
  });

  testWidgets('a case opens from its address with the overdue marker', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('case-C-2026-0412'),
    );
    await harness.signIn(tester, AdminStaffRole.admin);
    await _wait(tester);

    expect(find.text('Case C-2026-0412'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Assign to me'), findsOneWidget);
  });

  testWidgets('a case group row opens the list of its member cases', (
    tester,
  ) async {
    await openQueue(tester, AdminStaffRole.moderator);

    await tester.tap(find.text('Rooftop picnic'));
    await _wait(tester);

    expect(find.text('Case group'), findsOneWidget);
    expect(find.text('C-2026-0460'), findsOneWidget);
    expect(find.text('C-2026-0463'), findsOneWidget);
    expect(
      find.text('Every reporter of this group gets a reply.'),
      findsOneWidget,
    );

    await tester.tap(find.text('C-2026-0461'));
    await _wait(tester);

    expect(find.text('Case C-2026-0461'), findsOneWidget);
    expect(find.text('Case group'), findsWidgets);
  });

  testWidgets('an invitation file row opens the file with its reports', (
    tester,
  ) async {
    await openQueue(tester, AdminStaffRole.admin);

    // The file is due later than the event reviews of the seed, so it is
    // on the second page.
    await tester.tap(
      find.bySemanticsLabel(RegExp('Next', caseSensitive: false)).first,
    );
    await _wait(tester);
    await tester.tap(find.text('Invitations of Marat'));
    await _wait(tester);

    expect(find.text('Reports in this file'), findsOneWidget);
    expect(find.text('Decide file'), findsOneWidget);
    expect(find.text('C-2026-0470'), findsOneWidget);
    expect(find.text('C-2026-0476'), findsOneWidget);
  });

  testWidgets('an earlier case of a party opens in the same screen', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('case-C-2026-0431'),
      size: const Size(1280, 3200),
    );
    await harness.signIn(tester, AdminStaffRole.moderator);
    await _wait(tester);
    expect(find.text('Case C-2026-0431'), findsOneWidget);
    expect(find.text('Earlier cases of the reporter'), findsOneWidget);

    // The first earlier case listed for the reporter, never the case itself.
    final table = tester.widget<KezinCaseListTable>(
      find.byType(KezinCaseListTable).first,
    );
    expect(table.rows, isNotEmpty);
    final next = table.rows.first.caseNumberLabel;
    expect(next, isNot('C-2026-0431'));

    await tester.tap(find.text(next).first);
    await _wait(tester);

    expect(find.text('Case $next'), findsOneWidget);
  });

  testWidgets('assigning to me shows the assignee and Unassign', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('case-C-2026-0412'),
    );
    await harness.signIn(tester, AdminStaffRole.moderator);
    await _wait(tester);
    expect(find.text('Unassigned'), findsOneWidget);

    await tester.tap(find.text('Assign to me'));
    await _wait(tester);

    expect(find.text('Assigned to Moderator.'), findsOneWidget);
    await tester.tap(find.text('Change assignee'));
    await _wait(tester);
    expect(find.text('Unassign'), findsOneWidget);
  });

  for (final role in [AdminStaffRole.moderator, AdminStaffRole.admin]) {
    testWidgets('${role.name} sees the assignment controls', (tester) async {
      await harness.pump(
        tester,
        initialPath: AdminModerationPaths.caseOf('case-C-2026-0431'),
      );
      await harness.signIn(tester, role);
      await _wait(tester);

      // The seeded case is the moderator's own already.
      expect(
        find.text('Assign to me'),
        role == AdminStaffRole.moderator ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.text('Change assignee'));
      await _wait(tester);
      expect(find.text('Unassign'), findsOneWidget);
    });
  }

  testWidgets('support opens a case read-only', (tester) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('case-C-2026-0431'),
    );
    await harness.signIn(tester, AdminStaffRole.support);
    await _wait(tester);

    expect(find.text('Case C-2026-0431'), findsOneWidget);
    expect(find.text('Assign to me'), findsNothing);
    expect(find.text('Change assignee'), findsNothing);
  });

  testWidgets('a case that does not exist says so', (tester) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('nope'),
    );
    await harness.signIn(tester, AdminStaffRole.moderator);
    await _wait(tester);

    expect(find.text('Case not found'), findsOneWidget);
  });
}
