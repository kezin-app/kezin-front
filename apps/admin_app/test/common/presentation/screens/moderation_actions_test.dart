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

Finder _radio(String code) => find.byWidgetPredicate(
  (widget) => widget is KezinRadio && widget.label == code,
);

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
    String caseId,
    StaffRole role,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminModerationPaths.caseOf(caseId),
      size: const Size(1280, 3600),
    );
    await harness.signIn(tester, role);
    await _wait(tester);
  }

  /// The case page scrolls: bring [target] into view first.
  Future<void> tapVisible(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
  }

  Future<void> choose(WidgetTester tester, Finder field, String option) async {
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text(option).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(option).last);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder field(String label) => find.byWidgetPredicate(
    (widget) => widget is KezinSelectField && widget.label == label,
  );

  Finder reason() => find.descendant(
    of: find.descendant(
      of: find.byType(KezinDialog<bool>),
      matching: find.byType(KezinTextArea),
    ),
    matching: find.byType(EditableText),
  );

  Future<void> fillAndApply(
    WidgetTester tester, {
    required String type,
    required String rule,
    required String why,
    String button = 'Apply',
  }) async {
    await choose(tester, field('Action'), type);
    await choose(tester, field('Rule'), rule);
    await tester.enterText(reason(), why);
    await tester.tap(_dialogButton(button));
    await _wait(tester);
  }

  testWidgets('a moderator hides content and the case shows the action', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0412', StaffRole.moderator);
    expect(find.text('No actions on this case yet.'), findsOneWidget);

    await tapVisible(tester, find.text('Apply action'));
    await _wait(tester);
    await fillAndApply(
      tester,
      type: 'Hide content',
      rule: 'R6 · Harassment or stalking',
      why: 'The organizer harassed a participant.',
    );

    expect(find.text('Applied: Content hidden.'), findsOneWidget);
    expect(find.text('Content hidden (active)'), findsOneWidget);
    expect(
      find.text('R6: The organizer harassed a participant.'),
      findsOneWidget,
    );
    // An immutable record: nothing to edit or delete.
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('a rule and a reason are needed before anything is sent', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0412', StaffRole.moderator);
    await tapVisible(tester, find.text('Apply action'));
    await _wait(tester);
    await choose(tester, field('Action'), 'Warn the user');
    await tester.tap(_dialogButton('Apply'));
    await _wait(tester);

    expect(find.text('Choose the rule the action cites.'), findsOneWidget);
    expect(find.text('Write the reason.'), findsOneWidget);
    expect(find.text('No actions on this case yet.'), findsOneWidget);
  });

  testWidgets('a suspension takes its days and shows its dates', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0412', StaffRole.admin);
    await tapVisible(tester, find.text('Apply action'));
    await _wait(tester);
    await choose(tester, field('Action'), 'Suspend the account');
    await choose(tester, field('Rule'), 'P12 · Harassment, threats, doxxing');
    await tester.enterText(reason(), 'Threats at the meetup');
    await tester.enterText(
      find
          .descendant(
            of: find.widgetWithText(KezinTextField, 'Duration, days'),
            matching: find.byType(EditableText),
          )
          .first,
      '14',
    );
    await tester.tap(_dialogButton('Apply'));
    await _wait(tester);

    expect(find.text('Suspension (active)'), findsOneWidget);
    expect(find.textContaining('From '), findsWidgets);
  });

  testWidgets('S1 triage leads to the interim measure, which clears the flag', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0412', StaffRole.moderator);
    await tester.tap(_radio('S1'));
    await tester.pump();
    await tapVisible(tester, find.text('Set severity'));
    await _wait(tester);

    expect(find.text('Interim measure required'), findsOneWidget);
    await tester.tap(_dialogButton('Apply interim measure'));
    await _wait(tester);
    await fillAndApply(
      tester,
      type: 'Hide content',
      rule: 'R1 · Threat or dangerous behavior',
      why: 'A threat in the description.',
    );

    expect(find.text('Interim measure pending'), findsNothing);
    expect(find.text('Content hidden, interim (active)'), findsOneWidget);
  });

  testWidgets('an interim measure can be restored', (tester) async {
    await openCase(tester, 'case-C-2026-0431', StaffRole.moderator);
    expect(find.text('Profile photo hidden, interim (active)'), findsOneWidget);

    await tapVisible(tester, find.text('Restore'));
    await _wait(tester);
    await tester.tap(_dialogButton('Restore'));
    await _wait(tester);

    expect(
      find.text('Profile photo hidden, interim (reverted)'),
      findsOneWidget,
    );
    expect(find.text('Restored (active)'), findsOneWidget);
    // Nothing left to restore except the restore itself, which has no button.
    expect(find.text('Restore'), findsNothing);
  });

  testWidgets('an event that changed meanwhile reloads the case', (
    tester,
  ) async {
    await openCase(tester, 'case-group-1-1', StaffRole.moderator);
    await tapVisible(tester, find.text('Apply action'));
    await _wait(tester);
    await fillAndApply(
      tester,
      type: 'Hide content',
      rule: 'P6 · Fraud and deception',
      why: 'Money was asked at the door.',
    );

    expect(
      find.textContaining('The event changed meanwhile'),
      findsOneWidget,
    );
    expect(find.text('No actions on this case yet.'), findsOneWidget);
  });

  testWidgets('support is offered no action controls', (tester) async {
    await openCase(tester, 'case-C-2026-0431', StaffRole.support);

    expect(find.text('Case C-2026-0431'), findsOneWidget);
    expect(find.text('Profile photo hidden, interim (active)'), findsOneWidget);
    expect(find.text('Apply action'), findsNothing);
    expect(find.text('Restore'), findsNothing);
  });
}
