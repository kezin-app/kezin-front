import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// The seeded fake answers after a short delay.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await ShellHarness.settle(tester);
}

Finder _pageButton(String label) => find.widgetWithText(KezinButton, label);

Finder _dialogButton(String label) => find.descendant(
  of: find.byType(KezinDialog<bool>),
  matching: find.widgetWithText(KezinButton, label),
);

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> openCase(
    WidgetTester tester,
    String number,
    StaffRole role,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf('case-C-2026-$number'),
      size: const Size(1280, 3600),
    );
    await harness.signIn(tester, role);
    await _wait(tester);
  }

  Future<void> tapVisible(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
  }

  testWidgets('a pilot review is approved with no rule', (tester) async {
    await openCase(tester, '0445', StaffRole.moderator);

    expect(find.text('Pre-publication review'), findsOneWidget);
    expect(find.text('Pilot review of a Public Event'), findsOneWidget);
    expect(find.text('Maximum decision time'), findsOneWidget);

    await tapVisible(tester, _pageButton('Approve event'));
    await _wait(tester);
    await tester.tap(_dialogButton('Approve event'));
    await _wait(tester);

    expect(find.text('Applied: Event approved.'), findsOneWidget);
    expect(find.text('Event approved (active)'), findsOneWidget);
    expect(_pageButton('Approve event'), findsNothing);
    expect(find.text('Post-publication review'), findsOneWidget);
  });

  testWidgets('an event published meanwhile offers the post review', (
    tester,
  ) async {
    await openCase(tester, '0449', StaffRole.admin);
    expect(find.text('Pre-publication review'), findsOneWidget);

    await tapVisible(tester, _pageButton('Approve event'));
    await _wait(tester);
    await tester.tap(_dialogButton('Approve event'));
    await _wait(tester);

    expect(
      find.textContaining('The event changed meanwhile'),
      findsOneWidget,
    );
    expect(find.text('Post-publication review'), findsOneWidget);
    expect(
      find.text('Auto-approved, flagged for post-publication review'),
      findsOneWidget,
    );
    expect(_pageButton('Keep published'), findsOneWidget);
    expect(_pageButton('Approve event'), findsNothing);
  });

  testWidgets('an always-reviewed event is marked, and Support only reads', (
    tester,
  ) async {
    await openCase(tester, '0446', StaffRole.support);

    expect(find.text('Always reviewed'), findsOneWidget);
    expect(find.text('Two-person Public Event'), findsOneWidget);
    expect(_pageButton('Approve event'), findsNothing);
    expect(_pageButton('Decline event'), findsNothing);
  });
}
