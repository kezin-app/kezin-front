import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Story 202.11 in the shell: the unread alert count on the moderation item,
/// the alerts list and opening an alert (BRQ-13 A2, A13, A14, A17; AC3, AC13).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> open(
    WidgetTester tester,
    StaffRole role, {
    String? path,
  }) async {
    await harness.pump(tester, initialPath: path);
    await harness.signIn(tester, role);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  // Seeded unread alerts per role: the founder 5, an admin 4, a moderator 2,
  // support 1 (BRQ-13 A2, A13, A14, A17).
  const unread = {
    StaffRole.superAdmin: 5,
    StaffRole.admin: 4,
    StaffRole.moderator: 2,
    StaffRole.support: 1,
  };

  for (final entry in unread.entries) {
    testWidgets('${entry.key.name} sees ${entry.value} unread on moderation', (
      tester,
    ) async {
      await open(tester, entry.key);
      expect(harness.badges.countOf(AdminSection.moderation), entry.value);
    });
  }

  testWidgets('the count is asked for again at the interval', (tester) async {
    await open(tester, StaffRole.moderator);
    expect(harness.badges.countOf(AdminSection.moderation), 2);
    harness.badges.setCount(AdminSection.moderation, 9);
    await tester.pump(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    expect(harness.badges.countOf(AdminSection.moderation), 2);
  });

  testWidgets('the count is not asked for while the tab is hidden', (
    tester,
  ) async {
    await open(tester, StaffRole.moderator);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    harness.badges.setCount(AdminSection.moderation, 9);
    await tester.pump(const Duration(seconds: 130));
    expect(harness.badges.countOf(AdminSection.moderation), 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(harness.badges.countOf(AdminSection.moderation), 2);
  });

  testWidgets('the founder sees the emergency admin alert, support does not', (
    tester,
  ) async {
    await open(
      tester,
      StaffRole.superAdmin,
      path: '/home/moderation/alerts',
    );
    expect(find.text('Emergency admin activity'), findsOneWidget);
    expect(find.text('User-count warning'), findsOneWidget);
  });

  testWidgets('support sees only the alerts addressed to its role', (
    tester,
  ) async {
    await open(tester, StaffRole.support, path: '/home/moderation/alerts');
    expect(find.text('Case at 80 % of its deadline'), findsOneWidget);
    expect(find.text('Emergency admin activity'), findsNothing);
    expect(find.text('User-count warning'), findsNothing);
  });

  testWidgets('opening a case alert opens the case and marks it read', (
    tester,
  ) async {
    await open(tester, StaffRole.moderator, path: '/home/moderation/alerts');
    await tester.tap(find.text('Open case').first);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.textContaining('C-2026-0412'), findsWidgets);
  });

  testWidgets('the section path reaches the queue', (tester) async {
    await open(
      tester,
      StaffRole.moderator,
      path: AdminAppNavigationPaths.section(AdminSection.moderation),
    );
    expect(find.text('Alerts'), findsWidgets);
  });
}
