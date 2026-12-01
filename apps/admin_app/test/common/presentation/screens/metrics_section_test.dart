import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Epic 206 in the shell: the metrics section with its seeded fake servers
/// (BRQ-13 S4, S8, 4.2, R11, R14; BRQ-14 S4).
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
    await harness.pump(
      tester,
      initialPath:
          path ?? AdminAppNavigationPaths.section(AdminSection.metrics),
    );
    await harness.signIn(tester, role);
    // The seeded fakes answer after a short delay.
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  for (final role in [
    StaffRole.superAdmin,
    StaffRole.admin,
    StaffRole.moderator,
  ]) {
    testWidgets('${role.name} opens the three blocks of the metrics', (
      tester,
    ) async {
      await open(tester, role);

      expect(find.text('Weekly Attended Participations'), findsOneWidget);
      expect(find.text('Attendance Rate per event'), findsOneWidget);
      expect(find.text('Fill Rate per event'), findsOneWidget);
      expect(find.text('Metrics is coming soon'), findsNothing);
    });
  }

  testWidgets('an admin sees the export of the weekly and event blocks', (
    tester,
  ) async {
    await open(tester, StaffRole.admin);

    expect(find.text('Export CSV'), findsNWidgets(2));
  });

  testWidgets('a moderator reads the metrics and has no export', (
    tester,
  ) async {
    await open(tester, StaffRole.moderator);

    expect(find.text('Weekly Attended Participations'), findsOneWidget);
    expect(find.text('Export CSV'), findsNothing);
  });

  testWidgets('Support does not see the section', (tester) async {
    await open(tester, StaffRole.support);

    expect(find.text('Weekly Attended Participations'), findsNothing);
    expect(find.text('Not available for your role'), findsOneWidget);
  });
}
