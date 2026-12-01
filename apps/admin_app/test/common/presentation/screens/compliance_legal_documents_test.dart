import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Story 207.2 in the shell: the legal document versions by role (BRQ-14 S2,
/// A3, 4.6; BRQ-13 4.2).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> open(
    WidgetTester tester,
    StaffRole role, {
    String path = '/home/compliance/legal-documents',
  }) async {
    await harness.pump(tester, initialPath: path);
    await harness.signIn(tester, role);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  testWidgets('the section start links to the legal documents', (tester) async {
    await open(
      tester,
      StaffRole.support,
      path: AdminAppNavigationPaths.section(AdminSection.compliance),
    );
    await tester.tap(find.text('Legal documents'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Terms of service'), findsWidgets);
  });

  testWidgets('an admin lists the versions and may create a draft', (
    tester,
  ) async {
    await open(tester, StaffRole.admin);
    expect(find.text('Privacy policy'), findsWidgets);
    expect(find.widgetWithText(KezinButton, 'New version'), findsOneWidget);
  });

  for (final role in [StaffRole.moderator, StaffRole.support]) {
    testWidgets('${role.name} reads the versions and cannot create one', (
      tester,
    ) async {
      await open(tester, role);
      expect(find.text('Terms of service'), findsWidgets);
      expect(find.widgetWithText(KezinButton, 'New version'), findsNothing);
    });
  }

  testWidgets('an admin announces a draft with KK and RU texts', (
    tester,
  ) async {
    await open(
      tester,
      StaffRole.admin,
      path:
          '/home/compliance/legal-documents/'
          '70000000-0000-4000-8000-000000000003',
    );
    expect(find.text('Terms of service 1.1'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await ShellHarness.settle(tester);
    final later = DateTime.now().add(const Duration(days: 30));
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDateField),
        matching: find.byType(EditableText),
      ),
      '${later.month}/${later.day}/${later.year}',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Announce').last);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Announced'), findsWidgets);
    expect(find.text('Draft'), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Announce'), findsNothing);
  });

  testWidgets('a draft with no text cannot be announced', (tester) async {
    await open(
      tester,
      StaffRole.admin,
      path:
          '/home/compliance/legal-documents/'
          '70000000-0000-4000-8000-000000000006',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await ShellHarness.settle(tester);
    final later = DateTime.now().add(const Duration(days: 30));
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDateField),
        matching: find.byType(EditableText),
      ),
      '${later.month}/${later.day}/${later.year}',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Announce').last);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(
      find.text('Write the Kazakh and Russian texts first.'),
      findsOneWidget,
    );
  });

  testWidgets('the first version of a type can be published now', (
    tester,
  ) async {
    await open(
      tester,
      StaffRole.superAdmin,
      path:
          '/home/compliance/legal-documents/'
          '70000000-0000-4000-8000-000000000005',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Publish now'));
    await ShellHarness.settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Publish now').last);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Effective'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Publish now'), findsNothing);
  });
}
