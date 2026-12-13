import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../support/case_ui_support.dart';

final _l10n = l10nOf(const Locale('en'));
const _queueList = FakeQueueRemoteDataSource.listOp;

Finder _section(String title) => find.byWidgetPredicate(
  (widget) => widget is KezinCaseSection && widget.title == title,
  description: 'the section "$title"',
);

Future<AdminTestRouter> _openQueue(WidgetTester tester) async {
  final router = await pumpAdminRoutes(
    tester,
    routes: adminModerationRoutes,
    path: AdminModerationNavigationPaths.queue,
  );
  await settleAdmin(tester);
  return router;
}

Future<void> _search(WidgetTester tester, String number) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(KezinSearchBar),
      matching: find.byType(EditableText),
    ),
    number,
  );
  await tester.pump();
  await tester.tap(buttonLabelled(_l10n.queueCaseSearchSubmit));
  await settleAdmin(tester);
}

/// Regression tests of the Web Admin QA pass (BRQ-13).
void main() {
  testWidgets('a malformed case id offers the way back to the queue', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, 'not-a-case');

    await tester.tap(buttonLabelled(_l10n.moderationBackToQueue));
    await settleAdmin(tester);

    expect(buttonLabelled(_l10n.queueRefresh), findsOneWidget);
  });

  testWidgets('a staff case shows no report fields', (tester) async {
    await startAs(AdminStaffRole.admin);
    await openCase(tester, SeededCase.staff, size: tallContent);

    expect(_section(_l10n.caseSectionStaffReport), findsOneWidget);
    expect(_section(_l10n.caseSectionReport), findsNothing);
    expect(find.text(_l10n.caseNoDescription), findsNothing);
    expect(find.text(_l10n.caseReporterGuest), findsNothing);
  });

  testWidgets('an event review shows no report fields and no triage', (
    tester,
  ) async {
    await startAs(AdminStaffRole.admin);
    await openCase(tester, SeededCase.reviewPilot, size: tallContent);

    expect(_section(_l10n.caseSectionReport), findsNothing);
    expect(find.text(_l10n.caseNoDescription), findsNothing);
    expect(find.text(_l10n.caseFactTriageDeadline), findsNothing);
  });

  testWidgets('a case that is already mine offers no "Assign to me" and, once '
      'triaged, no triage deadline', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.triaged, size: tallContent);

    expect(buttonLabelled(_l10n.caseAssignToMe), findsNothing);
    expect(find.text(_l10n.caseFactTriageDeadline), findsNothing);
  });

  testWidgets('the appeal of a decision shows the appealed action', (
    tester,
  ) async {
    await startAs(AdminStaffRole.admin);
    await openCase(tester, SeededCase.appealDecision, size: tallContent);
    await settleAdmin(tester);

    expect(find.text(_l10n.caseAppealFactAction), findsOneWidget);
    expect(find.text(_l10n.caseAppealFactReason), findsOneWidget);
    expect(find.text(_l10n.caseAppealFactActionDate), findsOneWidget);
    expect(buttonLabelled(_l10n.caseAppealOpenOriginal), findsOneWidget);
  });

  testWidgets('the invitation file preview shows no raw placeholder', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    await openFile(tester, 'file-1', size: tallContent);
    await tester.tap(buttonLabelled(_l10n.inviteFileDecideButton));
    await settleAdmin(tester);
    await tester.tap(
      find.descendant(
        of: openDialog(),
        matching: find.text(InvitationFileDecision.noViolation.label(_l10n)),
      ),
    );
    await tester.pump();
    await choose(
      tester,
      selectField(_l10n.caseReplyTemplateLabel),
      'No violation found',
    );

    expect(
      find.textContaining(_l10n.inviteFilePreviewCaseNumber),
      findsOneWidget,
    );
    expect(find.textContaining('{case_number}'), findsNothing);
  });

  testWidgets('a case that left the queue is found by its number', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    final router = await _openQueue(tester);

    await _search(tester, ' c-2026-0412 ');

    expect(router.openedPaths, [
      AdminModerationPaths.caseOf(SeededCase.report),
    ]);
  });

  testWidgets('an unknown case number says so and opens nothing', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    final router = await _openQueue(tester);

    await _search(tester, 'C-1999-0001');

    expect(find.text(_l10n.queueCaseNotFound), findsOneWidget);
    expect(router.openedPaths, isEmpty);
  });

  testWidgets('the queue reloads when it comes back into view', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await _openQueue(tester);
    await _search(tester, 'C-2026-0412');
    final before = FakeCallControl.instance.calls(_queueList);

    await tester.tap(backAction(const Locale('en')));
    await settleAdmin(tester);

    expect(FakeCallControl.instance.calls(_queueList), before + 1);
  });

  testWidgets('a review row in the queue shows why the event is in review', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    await _openQueue(tester);

    final table = tester.widget<KezinQueueTable>(find.byType(KezinQueueTable));
    final review = table.rows.firstWhere(
      (row) => row.caseNumberLabel == 'C-2026-0448',
    );
    expect(
      review.categoryLabel,
      '${_l10n.caseEventReasonGenderRestricted}, '
      '${_l10n.caseEventReasonStopWordAmbiguous}',
    );
  });
}
