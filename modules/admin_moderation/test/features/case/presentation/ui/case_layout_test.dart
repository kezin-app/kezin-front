import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

/// Every screen of the case feature lays out at the shell's content size in
/// each interface language with realistic seeded data: a `testWidgets` fails
/// on an overflow or any other Flutter exception by itself.
void main() {
  const cases = {
    'report': SeededCase.report,
    'triaged report with an interim measure': SeededCase.triaged,
    'guest complaint': SeededCase.guest,
    'objection': SeededCase.objection,
    'appeal of a decision': SeededCase.appealDecision,
    'pre-publication review': SeededCase.reviewPilot,
    'flagged review': SeededCase.reviewFlagged,
    'staff case': SeededCase.staff,
    'running age check': SeededCase.agePending,
    'group member': SeededCase.groupMember,
  };
  for (final locale in languages) {
    for (final entry in cases.entries) {
      testWidgets(
        'the case page of a ${entry.key} fits in ${locale.languageCode}',
        (tester) async {
          await startAs(AdminStaffRole.admin);
          await openCase(tester, entry.value, locale: locale);
          expect(tester.takeException(), isNull);
          expect(find.byType(Scrollable), findsWidgets);
        },
      );
    }
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      testWidgets(
        'the case page fits for ${role.name} in ${locale.languageCode}',
        (tester) async {
          await startAs(role);
          await openCase(tester, SeededCase.report, locale: locale);
          expect(tester.takeException(), isNull);
        },
      );
    }
    for (final id in ['file-1', 'file-2']) {
      testWidgets('the invitation file $id fits in ${locale.languageCode}', (
        tester,
      ) async {
        await startAs(AdminStaffRole.moderator);
        await openFile(tester, id, locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('the case group fits in ${locale.languageCode}', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openGroup(tester, 'group-1', locale: locale);
      expect(tester.takeException(), isNull);
    });
    testWidgets('the action dialog fits in ${locale.languageCode}', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, locale: locale);
      await tapVisible(
        tester,
        buttonLabelled(l10nOf(locale).caseActionApplyButton),
      );
      await settleAdmin(tester);
      expect(tester.takeException(), isNull);
      expect(openDialog(), findsOneWidget);
    });
  }
}
