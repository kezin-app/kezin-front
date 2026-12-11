import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Story 207.1 in the shell: the compliance section, the action log and the
/// access log by role (BRQ-13 R6, R7, 4.2; AC6, AC13; Q-AUDITS-1).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  final section = sectionPath(AdminSection.compliance);

  Future<void> open(
    WidgetTester tester,
    AdminStaffRole role, {
    String? path,
  }) async {
    await harness.pump(tester, initialPath: path ?? section);
    await harness.signIn(tester, role);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  testWidgets('an admin sees both logs and opens the action log', (
    tester,
  ) async {
    await open(tester, AdminStaffRole.admin);
    expect(find.text('Action log'), findsOneWidget);
    expect(find.text('Access log'), findsOneWidget);
    await tester.tap(find.text('Action log'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('reports.moderation_action.applied'), findsWidgets);
    expect(find.text('Entries cannot be edited or deleted'), findsOneWidget);
  });

  testWidgets('a moderator sees the action log but not the access log', (
    tester,
  ) async {
    await open(tester, AdminStaffRole.moderator);
    expect(find.text('Action log'), findsOneWidget);
    expect(find.text('Access log'), findsNothing);
  });

  testWidgets('support sees no log', (tester) async {
    await open(tester, AdminStaffRole.support);
    expect(find.text('Action log'), findsNothing);
    expect(find.text('Access log'), findsNothing);
    expect(find.text('Legal documents'), findsOneWidget);
  });

  testWidgets('the emergency filter lists the emergency admin only', (
    tester,
  ) async {
    await open(
      tester,
      AdminStaffRole.superAdmin,
      path: '/home/compliance/action-log',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    // The filters slide in over the page.
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Emergency admin only'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    // Apply closes them, so the result is in view.
    expect(find.text('Emergency admin only'), findsNothing);
    expect(find.text('Emergency admin'), findsWidgets);
    expect(find.text('Aigerim Admin'), findsNothing);
    expect(find.text('Marat Moderator'), findsNothing);
  });

  testWidgets('a moderator who opens the access log gets the 403 state', (
    tester,
  ) async {
    await open(
      tester,
      AdminStaffRole.moderator,
      path: '/home/compliance/access-log',
    );
    expect(find.byType(KezinStateView), findsOneWidget);
    expect(find.text('Full profile view'), findsNothing);
  });

  testWidgets('an admin reads the access log with its notice', (tester) async {
    await open(
      tester,
      AdminStaffRole.admin,
      path: '/home/compliance/access-log',
    );
    expect(find.text('Entries are removed after 12 months'), findsOneWidget);
    expect(find.text('Full profile view'), findsWidgets);
  });
}
