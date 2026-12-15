import 'package:admin_app/src/shell/admin_sidebar.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/shell_harness.dart';

/// The seeded fake answers after a short delay.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await ShellHarness.settle(tester);
}

/// Back across sections, deep links, unknown addresses and double clicks in
/// the admin shell (BRQ-13 4.2).
void main() {
  usePackageAssets();

  const caseNumber = 'C-2026-0412';
  const profileButton = "Open the owner's profile";
  const eventButton = 'Open the event card';
  const knownUser = '00000000-0000-4000-8000-000000000001';

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> open(WidgetTester tester, String path) async {
    await harness.pump(
      tester,
      initialPath: path,
      size: const Size(1600, 1400),
      fromAddressBar: true,
    );
    await harness.signIn(tester, AdminStaffRole.superAdmin);
    await _wait(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pump();
    await tester.tap(find.text(text).first);
    await _wait(tester);
  }

  Future<void> section(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AdminSidebar),
        matching: find.text(label),
      ),
    );
    await _wait(tester);
  }

  /// The Back of the screen shown: a text button or an icon button.
  Finder backButton() {
    final text = find.textContaining(RegExp('^Back'));
    if (text.evaluate().isNotEmpty) return text;
    return find.byWidgetPredicate(
      (widget) => widget is KezinIconButton && widget.semanticLabel == 'Back',
    );
  }

  Future<void> back(WidgetTester tester) async {
    await tester.ensureVisible(backButton().first);
    await tester.pump();
    await tester.tap(backButton().first);
    await _wait(tester);
  }

  String url() => harness.router.currentUrl;

  for (final (name, button, label, list) in [
    ('the profile', profileButton, 'Users', '/home/users'),
    ('the event card', eventButton, 'Events', '/home/events'),
  ]) {
    testWidgets('Back on $name returns to the case', (tester) async {
      await open(tester, sectionPath(AdminSection.moderation));
      await tap(tester, caseNumber);
      final caseUrl = url();

      await tap(tester, button);
      expect(url(), startsWith('$list/'));

      await back(tester);
      expect(url(), caseUrl);
      expect(find.text('Case $caseNumber'), findsOneWidget);

      // The section itself still leads to its list.
      await section(tester, label);
      expect(url(), list);
    });

    testWidgets('$label selected again on $name shows the list', (
      tester,
    ) async {
      await open(tester, sectionPath(AdminSection.moderation));
      await tap(tester, caseNumber);
      await tap(tester, button);

      await section(tester, label);

      expect(url(), list);
      expect(backButton(), findsNothing);
    });
  }

  /// Opens a profile from the users list, with the access reason asked when
  /// it is not opened from a case, and starts an action on it.
  Future<String> startAction(WidgetTester tester) async {
    await open(tester, sectionPath(AdminSection.users));
    await tap(tester, 'Aigerim S.');
    await tap(tester, 'User support');
    await tap(tester, 'Open profile');
    final profileUrl = url();

    await tap(tester, 'Apply action');
    expect(url(), startsWith('/home/moderation/user-action/'));
    return profileUrl;
  }

  /// Picks [option] in the select field of the action dialog called [label].
  Future<void> choose(WidgetTester tester, String label, String option) async {
    final field = find.byWidgetPredicate(
      (widget) => widget is KezinSelectField && widget.label == label,
    );
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _wait(tester);
    await tester.ensureVisible(find.text(option).last);
    await tester.pump();
    await tester.tap(find.text(option).last);
    await _wait(tester);
  }

  testWidgets('cancelling an action returns to the profile it started on', (
    tester,
  ) async {
    final profileUrl = await startAction(tester);

    await tap(tester, 'Cancel');
    expect(url(), profileUrl);
    await back(tester);
    expect(url(), '/home/users');
  });

  testWidgets('Back returns along the whole chain across sections', (
    tester,
  ) async {
    final profileUrl = await startAction(tester);

    // Confirming registers the case, which replaces the action step.
    await choose(tester, 'Action', 'Warn the user');
    await choose(tester, 'Rule', 'P15 · Spam');
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinTextArea),
        matching: find.byType(EditableText),
      ),
      'Spam in messages',
    );
    await tap(tester, 'Apply');
    await _wait(tester);
    final caseUrl = url();
    expect(caseUrl, startsWith('/home/moderation/cases/'));

    await tap(tester, profileButton);
    expect(url(), startsWith('/home/users/profile/'));

    await back(tester);
    expect(url(), caseUrl);
    await back(tester);
    expect(url(), profileUrl);
    await back(tester);
    expect(url(), '/home/users');
  });

  testWidgets('Back on a profile opened from its list stays in Users', (
    tester,
  ) async {
    await open(tester, sectionPath(AdminSection.moderation));
    await tap(tester, caseNumber);
    await tap(tester, profileButton);
    await section(tester, 'Users');

    harness.pathOpener.open('/home/users/profile/$knownUser?caseId=c');
    await _wait(tester);
    await back(tester);

    expect(url(), '/home/users');
  });

  testWidgets('a double click opens a screen once', (tester) async {
    await open(tester, sectionPath(AdminSection.moderation));

    await tester.tap(find.text(caseNumber));
    await tester.tap(find.text(caseNumber), warnIfMissed: false);
    await _wait(tester);
    await back(tester);

    expect(url(), '/home/moderation');
  });

  testWidgets('the same path opened twice pushes one screen', (tester) async {
    await open(tester, sectionPath(AdminSection.places));

    harness.pathOpener.open('/home/places/new');
    await tester.idle();
    harness.pathOpener.open('/home/places/new');
    await _wait(tester);
    await back(tester);

    expect(url(), '/home/places');
  });

  for (final address in [
    '/home/x',
    '/home/x/y',
    '/home/moderation/x',
    '/home/users/x',
    '/home/moderation/cases',
    '/home/events/e1/extra',
    '/home/compliance/x',
    '/home/places/p1/x',
    '/home/metrics/x/y',
    '/home/users/profile',
    '/home/users/profile/u1/x/y',
    '/nothing',
    '/nothing/deeper/still',
  ]) {
    testWidgets('$address shows Page not found', (tester) async {
      await open(tester, address);

      expect(tester.takeException(), isNull);
      expect(find.text('Page not found'), findsOneWidget);

      await section(tester, 'Users');
      expect(url(), '/home/users');
    });
  }

  testWidgets('an unknown address in an open tab shows Page not found', (
    tester,
  ) async {
    await open(tester, sectionPath(AdminSection.users));

    // An edited address: the browser reports it to the router.
    await tester.binding.handlePushRoute('/home/moderation/x/y');
    await _wait(tester);

    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('setting a password replaces the link with sign in', (
    tester,
  ) async {
    // The first demo token of the fake setup data source.
    const token = 'kezin-setup-demo-0000000000000000000001';
    await harness.pump(
      tester,
      initialPath: '/sign-in/password-setup?token=$token',
      fromAddressBar: true,
    );
    await harness.emit(
      tester,
      const StaffSessionState(status: StateStatus.success()),
    );
    await _wait(tester);

    final fields = find.byType(EditableText);
    await tester.enterText(fields.first, 'a-long-passphrase-9');
    await tester.enterText(fields.last, 'a-long-passphrase-9');
    await tap(tester, 'Set password');

    expect(url(), '/sign-in');
    expect(find.text('Set password'), findsNothing);
  });
}
