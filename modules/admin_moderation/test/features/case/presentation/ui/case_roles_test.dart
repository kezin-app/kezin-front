import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../support/case_ui_support.dart';

/// What each staff role sees on an open case (BRQ-13 4.2, R11, S1 step 3-5,
/// S2): Admin everything; Moderator works cases and applies actions;
/// Support reads cases and complaints and acts on nothing.
List<ShownWhen<AdminStaffRole>> _unassignedReport(
  AdminModerationLocalizations l10n,
  Locale locale,
) => [
  ShownWhen(
    'the case heading',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseTitle('C-2026-0412')),
  ),
  ShownWhen(
    'Refresh',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => buttonLabelled(l10n.caseRefresh),
  ),
  ShownWhen(
    'Back',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => backAction(locale),
  ),
  ShownWhen(
    'the report section (reporter text)',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionReport),
  ),
  ShownWhen(
    'the target as reported',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionTarget),
  ),
  ShownWhen(
    'the earlier cases of the reporter',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionReporterCases),
  ),
  ShownWhen(
    'the earlier cases of the target owner',
    brq: 'BRQ-13 S1 step 3',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionOwnerCases),
  ),
  ShownWhen(
    'the actions section',
    brq: 'BRQ-13 S2 step 4, R6',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionActions),
  ),
  ShownWhen(
    'the police report section',
    brq: 'BRQ-13 A9',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.casePoliceSection),
  ),
  ShownWhen(
    'the reply section',
    brq: 'BRQ-13 S1 step 5',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionReply),
  ),
  ShownWhen(
    'the timeline',
    brq: 'BRQ-13 R6',
    when: allRoles.toSet(),
    finder: () => find.text(l10n.caseSectionTimeline),
  ),
  ShownWhen(
    'Assign to me',
    brq: 'BRQ-13 4.2, 4.7 case.assignee',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseAssignToMe),
  ),
  ShownWhen(
    'Change assignee (the menu of the other staff members)',
    brq: 'BRQ-13 4.2, 4.7 case.assignee',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseChangeAssignee),
  ),
  ShownWhen(
    'the triage section',
    brq: 'BRQ-13 S1 step 4',
    when: actingRoles,
    finder: () => find.text(l10n.caseSectionTriage),
  ),
  ShownWhen(
    'Set severity',
    brq: 'BRQ-13 S1 step 4',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseTriageSubmit),
  ),
  ShownWhen(
    'Apply action',
    brq: 'BRQ-13 S2, 4.2 (Support applies no action)',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseActionApplyButton),
  ),
  ShownWhen(
    'Record police report',
    brq: 'BRQ-13 A9, 4.2',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.casePoliceRecordButton),
  ),
  ShownWhen(
    'the reply form (Send reply)',
    brq: 'BRQ-13 S1 step 5, 4.2',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseReplySubmit),
  ),
  ShownWhen(
    'the line "no reply sent yet" instead of the form',
    brq: 'BRQ-13 S1 step 5, 4.2',
    when: const {AdminStaffRole.support},
    finder: () => find.text(l10n.caseNoReply),
  ),
];

/// A case assigned to the moderator with an active interim measure.
List<ShownWhen<AdminStaffRole>> _assignedTriaged(
  AdminModerationLocalizations l10n,
) => [
  ShownWhen(
    'Change assignee (with Unassign)',
    brq: 'BRQ-13 4.2, 4.7 case.assignee',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseChangeAssignee),
  ),
  ShownWhen(
    'Restore on the active interim measure',
    brq: 'BRQ-13 A10, A18, 4.2',
    when: actingRoles,
    finder: () => buttonLabelled(l10n.caseActionRestoreButton),
  ),
  ShownWhen(
    'the measure itself as a record',
    brq: 'BRQ-13 R6',
    when: allRoles.toSet(),
    finder: () => find.textContaining(l10n.caseActionHideProfilePhoto),
  ),
  ShownWhen(
    'the assignee',
    brq: 'BRQ-13 4.7 case.assignee',
    when: allRoles.toSet(),
    finder: () => find.text('Moderator'),
  ),
];

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    for (final role in allRoles) {
      testWidgets(
        'an unassigned received report shows ${role.name} what it may use '
        '(${locale.languageCode})',
        (tester) async {
          await startAs(role);
          await openCase(tester, SeededCase.report, locale: locale);
          expectShownWhen(_unassignedReport(l10n, locale), role);
        },
      );

      testWidgets(
        'an assigned triaged case shows ${role.name} what it may use '
        '(${locale.languageCode})',
        (tester) async {
          await startAs(role);
          await openCase(tester, SeededCase.triaged, locale: locale);
          expectShownWhen(_assignedTriaged(l10n), role);
        },
      );
    }
  }

  for (final role in actingRoles) {
    testWidgets('the assignee menu offers ${role.name} the other staff members '
        'and Unassign', (tester) async {
      await startAs(role);
      await openCase(tester, SeededCase.triaged, size: tallContent);
      await openAssigneeMenu(tester);
      final l10n = l10nOf(const Locale('en'));
      // The list leaves out the signed-in member, so the super admin is
      // offered to the others only.
      expect(
        find.text(l10n.caseAssignTo('Super admin')),
        role == AdminStaffRole.superAdmin ? findsNothing : findsOneWidget,
      );
      expect(find.text(l10n.caseUnassign), findsOneWidget);
    });
  }

  for (final role in allRoles) {
    testWidgets('a 403 on the case shows the not-available state to '
        '${role.name}, never the case', (tester) async {
      await startAs(role);
      FakeCallControl.instance.failNext(
        'moderation_case.get',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await openCase(tester, SeededCase.report);
      final l10n = l10nOf(const Locale('en'));
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.text(l10n.caseTitle('C-2026-0412')), findsNothing);
      expect(find.text(l10n.caseSectionReport), findsNothing);
    });
  }

  testWidgets('support cannot assign, triage, act, reply or record a '
      'police report even on a case assigned to staff', (tester) async {
    await startAs(AdminStaffRole.support);
    await openCase(tester, SeededCase.triaged);
    final l10n = l10nOf(const Locale('en'));
    for (final label in [
      l10n.caseAssignToMe,
      l10n.caseChangeAssignee,
      l10n.caseActionApplyButton,
      l10n.casePoliceRecordButton,
      l10n.caseReplySubmit,
      l10n.caseTriageSubmit,
      l10n.caseActionRestoreButton,
    ]) {
      expect(buttonLabelled(label), findsNothing, reason: label);
    }
  });
}
