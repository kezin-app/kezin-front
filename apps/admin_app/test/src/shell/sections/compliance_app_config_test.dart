import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Story 207.3 in the shell: the app versions and the map configuration by
/// role (BRQ-01 S9, R15; BRQ-14 S3 step 4, R7; BRQ-13 4.2).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> open(WidgetTester tester, AdminStaffRole role) async {
    await harness.pump(tester, initialPath: '/home/compliance/app-config');
    await harness.signIn(tester, role);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  testWidgets('an admin raises the minimum version of a platform', (
    tester,
  ) async {
    await open(tester, AdminStaffRole.admin);
    expect(find.text('iOS'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await ShellHarness.settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Minimum version'),
      '1.4.0',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save versions'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Versions of iOS'), findsNothing);
    expect(find.text('1.2.0'), findsNothing);
  });

  testWidgets('a minimum above the latest is refused', (tester) async {
    await open(tester, AdminStaffRole.superAdmin);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await ShellHarness.settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Minimum version'),
      '9.0.0',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save versions'));
    await ShellHarness.settle(tester);
    expect(
      find.text('The minimum version cannot be above the latest version.'),
      findsOneWidget,
    );
  });

  testWidgets('the map attribution must keep the OSM credit', (tester) async {
    await open(tester, AdminStaffRole.admin);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Attribution'),
      'Tiles',
    );
    final save = find.widgetWithText(KezinButton, 'Save map');
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await ShellHarness.settle(tester);
    expect(
      find.textContaining('The attribution must contain'),
      findsOneWidget,
    );
  });

  for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
    testWidgets('${role.name} reads the versions and the map only', (
      tester,
    ) async {
      await open(tester, role);
      expect(find.text('iOS'), findsOneWidget);
      expect(find.widgetWithText(KezinButton, 'Change'), findsNothing);
      expect(find.widgetWithText(KezinButton, 'Save map'), findsNothing);
    });
  }

  testWidgets('the section start links to it', (tester) async {
    await harness.pump(tester, initialPath: '/home/compliance');
    await harness.signIn(tester, AdminStaffRole.support);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    await tester.tap(find.text('App versions and map'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(
      find.text('Raising the minimum makes the update mandatory'),
      findsOneWidget,
    );
  });
}
