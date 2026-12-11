import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Story 207.4 in the shell: the server parameters and the working-day
/// calendar by role (BRQ-04 A14; BRQ-13 R2, R3, AC2).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> open(WidgetTester tester, AdminStaffRole role) async {
    await harness.pump(tester, initialPath: '/home/compliance/server-config');
    await harness.signIn(tester, role);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  testWidgets('an admin ends the pilot review with a reason', (tester) async {
    await open(tester, AdminStaffRole.admin);
    expect(find.text('On'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').at(1));
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Enabled'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Reason'),
      'Pilot is over',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save value'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Some events always stay in review'), findsOneWidget);
  });

  testWidgets('the working-day calendar lists the seeded holidays', (
    tester,
  ) async {
    await open(tester, AdminStaffRole.superAdmin);
    await tester.tap(find.text('Working days'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Independence Day'), findsNWidgets(2));
    expect(find.widgetWithText(KezinButton, 'Mark a day'), findsOneWidget);
  });

  for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
    testWidgets('${role.name} reads without edit controls', (tester) async {
      await open(tester, role);
      expect(find.text('events.pilot_pre_review_enabled'), findsOneWidget);
      expect(find.widgetWithText(KezinButton, 'Change'), findsNothing);
    });
  }
}
