import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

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

  testWidgets('a moderator triages a received case and the case updates', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0450', StaffRole.moderator);

    expect(find.text('Triage'), findsOneWidget);
    // R5: the server's suggestion and repetition count.
    expect(find.text('Suggested severity: S1'), findsOneWidget);
    expect(
      find.text('2 actions of the same level in the last 12 months.'),
      findsOneWidget,
    );
    expect(find.text('Received'), findsWidgets);

    await tester.tap(_radio('S3'));
    await tester.pump();
    await tester.tap(find.text('Set severity'));
    await _wait(tester);

    expect(find.text('Severity set to S3.'), findsOneWidget);
    expect(find.text('Triaged'), findsWidgets);
    // No interim measure for S3.
    expect(find.text('Interim measure required'), findsNothing);
    expect(find.text('Interim measure pending'), findsNothing);
  });

  testWidgets('S1 opens the interim measure dialog and flags the case', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0412', StaffRole.admin);

    await tester.tap(_radio('S1'));
    await tester.pump();
    await tester.tap(find.text('Set severity'));
    await _wait(tester);

    expect(find.text('Interim measure required'), findsOneWidget);
    await tester.tap(find.text('Apply later'));
    await _wait(tester);

    expect(find.text('Interim measure required'), findsNothing);
    expect(find.text('Interim measure pending'), findsOneWidget);
  });

  testWidgets('the queue shows the severity and status that triage set', (
    tester,
  ) async {
    await openCase(tester, 'case-C-2026-0450', StaffRole.moderator);
    await tester.tap(_radio('S4'));
    await tester.pump();
    await tester.tap(find.text('Set severity'));
    await _wait(tester);

    await tester.tap(find.text('Back to the queue'));
    await _wait(tester);

    expect(find.byType(KezinQueueTable), findsOneWidget);
    expect(find.text('Triaged'), findsWidgets);
  });

  testWidgets('support is not offered triage', (tester) async {
    await openCase(tester, 'case-C-2026-0450', StaffRole.support);

    expect(find.text('Case C-2026-0450'), findsOneWidget);
    expect(find.text('Triage'), findsNothing);
    expect(find.text('Set severity'), findsNothing);
  });
}
