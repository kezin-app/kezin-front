import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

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

  Future<void> openUsers(WidgetTester tester, StaffRole role) async {
    await harness.pump(
      tester,
      initialPath: AdminAppNavigationPaths.section(AdminSection.users),
      size: const Size(1600, 1400),
    );
    await harness.signIn(tester, role);
    await _wait(tester);
  }

  for (final role in StaffRole.values) {
    testWidgets('$role finds the users with masked phones', (tester) async {
      await openUsers(tester, role);

      expect(find.text('Aigerim S.'), findsOneWidget);
      expect(find.text('•••• 0001'), findsOneWidget);
      expect(find.textContaining('+7701'), findsNothing);
    });
  }

  testWidgets('a search by phone lists one account', (tester) async {
    await openUsers(tester, StaffRole.support);

    await tester.tap(find.text('Phone').first);
    await ShellHarness.settle(tester);
    await tester.enterText(find.byType(EditableText), '+77010000002');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _wait(tester);

    expect(find.text('Daniyar K.'), findsOneWidget);
    expect(find.text('Aigerim S.'), findsNothing);
    expect(find.text('•••• 0002'), findsOneWidget);
  });

  testWidgets('an event ID lists the Organizer and the participants', (
    tester,
  ) async {
    await openUsers(tester, StaffRole.moderator);

    await tester.enterText(
      find.byType(EditableText),
      '11111111-1111-4111-8111-111111111111',
    );
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _wait(tester);

    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('Daniyar K.'), findsOneWidget);
    expect(find.text('Madina B.'), findsOneWidget);
    expect(find.text('Timur A.'), findsNothing);
  });

  testWidgets('a section switch returns to the list as it was left', (
    tester,
  ) async {
    await openUsers(tester, StaffRole.superAdmin);
    await tester.tap(find.text('Phone').first);
    await ShellHarness.settle(tester);
    await tester.enterText(find.byType(EditableText), '+77010000002');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _wait(tester);
    expect(find.text('Daniyar K.'), findsOneWidget);

    for (final screen in ['deletions', 'staff', 'deletions']) {
      harness.pathOpener.switchTo('/home/users/$screen');
      await _wait(tester);
      expect(harness.router.currentUrl, '/home/users/$screen');
    }
    harness.pathOpener.switchTo('/home/users');
    await _wait(tester);

    // The same screen with its search, not a new one over the others.
    expect(harness.router.currentUrl, '/home/users');
    expect(find.text('Daniyar K.'), findsOneWidget);
    expect(find.text('Aigerim S.'), findsNothing);
  });
}
