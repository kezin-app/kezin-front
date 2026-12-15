import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_seeding.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_police_report_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

final _l10n = l10nOf(const Locale('en'));
FakeCallControl _calls() => FakeCallControl.instance;

Finder _radio(String code) =>
    find.widgetWithText(KezinRadio<ReportSeverity>, code);

void main() {
  group('screen states', () {
    testWidgets('the first load shows a progress and no case', (tester) async {
      await startAs(AdminStaffRole.moderator);
      _calls().hold(FakeCaseRemoteDataSource.getOp);
      await openCase(tester, SeededCase.report, settle: false);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_calls().calls(FakeCaseRemoteDataSource.getOp), 1);
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(find.text(_l10n.caseTitle('C-2026-0412')), findsNothing);
      _calls().release(FakeCaseRemoteDataSource.getOp);
      await settleAdmin(tester);
      expect(find.text(_l10n.caseTitle('C-2026-0412')), findsOneWidget);
      expect(find.byType(KezinProgress), findsNothing);
    });

    testWidgets('a missing case says so and offers Back', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, 'case-missing');
      expect(find.text(_l10n.caseNotFoundTitle), findsOneWidget);
      expect(buttonLabelled(_l10n.caseBack), findsOneWidget);
    });

    testWidgets('a server error shows Retry and Retry loads the case', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      _calls().failNext(FakeCaseRemoteDataSource.getOp);
      await openCase(tester, SeededCase.report);
      expect(find.text(_l10n.caseErrorTitle), findsOneWidget);
      expect(find.text(_l10n.caseSectionReport), findsNothing);
      await tester.tap(buttonLabelled(_l10n.caseRetry));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseTitle('C-2026-0412')), findsOneWidget);
      expect(find.text(_l10n.caseErrorTitle), findsNothing);
    });

    testWidgets('a failed reload keeps the case and says so in a snackbar', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report);
      _calls().failNext(FakeCaseRemoteDataSource.getOp);
      await tester.tap(buttonLabelled(_l10n.caseRefresh));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_l10n.caseTitle('C-2026-0412')), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('results', () {
    testWidgets('assigning to me answers with a snackbar and shows the '
        'assignee', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tester.tap(buttonLabelled(_l10n.caseAssignToMe));
      await settleAdmin(tester);
      expect(
        find.text(_l10n.caseAssignedTo('Moderator')),
        findsOneWidget,
      );
      await openAssigneeMenu(tester);
      expect(find.text(_l10n.caseUnassign), findsOneWidget);
    });

    testWidgets('Assign to a staff member loads on the menu button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await expectAssigneeChoiceLoads(
        tester,
        item: _l10n.caseAssignTo('Admin'),
        operation: FakeCaseRemoteDataSource.assignOp,
      );
    });

    testWidgets('a failed assignment is a snackbar and changes nothing', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      _calls().failNext(FakeCaseRemoteDataSource.assignOp);
      await tester.tap(buttonLabelled(_l10n.caseAssignToMe));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseAssignError), findsOneWidget);
      await openAssigneeMenu(tester);
      expect(find.text(_l10n.caseUnassign), findsNothing);
    });

    testWidgets('triage: Set severity waits for a choice, then answers with '
        'a snackbar and the status Triaged', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      expect(
        isDisabled(tester, buttonLabelled(_l10n.caseTriageSubmit)),
        isTrue,
      );
      await tester.tap(_radio('S2'));
      await tester.pump();
      await tester.tap(buttonLabelled(_l10n.caseTriageSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseTriageSaved('S2')), findsOneWidget);
      expect(find.text('Triaged'), findsWidgets);
    });

    testWidgets('triage S1 opens the interim dialog that has no dismissal '
        'but "Apply later", which keeps the case flagged', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tester.tap(_radio('S1'));
      await tester.pump();
      await tester.tap(buttonLabelled(_l10n.caseTriageSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseInterimDialogTitle), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l10n.caseInterimDialogTitle), findsOneWidget);
      await tester.tap(dialogButton(_l10n.caseInterimDialogLater));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseInterimDialogTitle), findsNothing);
      expect(find.text(_l10n.caseInterimBannerTitle), findsOneWidget);
      expect(_calls().calls(FakeActionRemoteDataSource.createOp), 0);
    });

    testWidgets('the police report is recorded as an immutable entry', (
      tester,
    ) async {
      await startAs(AdminStaffRole.admin);
      await openCase(tester, SeededCase.report, size: tallContent);
      expect(find.text(_l10n.casePoliceNone), findsOneWidget);
      await tapVisible(tester, buttonLabelled(_l10n.casePoliceRecordButton));
      await settleAdmin(tester);
      await tester.enterText(
        find
            .descendant(of: openDialog(), matching: find.byType(EditableText))
            .first,
        'KUI-7',
      );
      await tester.pump();
      await tester.tap(dialogButton(_l10n.casePoliceSubmit));
      await settleSlow(tester);
      expect(find.text(_l10n.casePoliceNone), findsNothing);
      expect(find.text(_l10n.casePoliceEntry('KUI-7')), findsOneWidget);
      expect(find.text(_l10n.casePoliceImmutable), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a police report needs a reference: nothing is sent', (
      tester,
    ) async {
      await startAs(AdminStaffRole.admin);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.casePoliceRecordButton));
      await settleAdmin(tester);
      await tester.tap(dialogButton(_l10n.casePoliceSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.casePoliceErrorRef), findsOneWidget);
      expect(_calls().calls(FakePoliceReportRemoteDataSource.recordOp), 0);
    });
  });

  group('the action dialog', () {
    testWidgets('Apply stays off until an action type is chosen', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      expect(isDisabled(tester, dialogButton(_l10n.caseActionSubmit)), isTrue);
    });

    testWidgets('a restrictive action without rule and reason is refused '
        'with messages on the fields (AC6)', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseActionTypeLabel),
        _l10n.caseActionChoiceWarn,
      );
      await tester.tap(dialogButton(_l10n.caseActionSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseActionErrorRule), findsOneWidget);
      expect(find.text(_l10n.caseActionErrorReason), findsOneWidget);
      expect(_calls().calls(FakeActionRemoteDataSource.createOp), 0);
      expect(openDialog(), findsOneWidget);
    });

    testWidgets('a suspension needs its days (7 to 90)', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseActionTypeLabel),
        _l10n.caseActionChoiceSuspend,
      );
      expect(find.text(_l10n.caseActionNoticeSuspendTitle), findsOneWidget);
      await tester.tap(dialogButton(_l10n.caseActionSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseActionErrorDuration(7, 90)), findsOneWidget);
      expect(_calls().calls(FakeActionRemoteDataSource.createOp), 0);
    });

    testWidgets('a restriction needs its kind and days (7 to 30)', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseActionTypeLabel),
        _l10n.caseActionChoiceRestrict,
      );
      await tester.tap(dialogButton(_l10n.caseActionSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseActionErrorRestriction), findsOneWidget);
      expect(find.text(_l10n.caseActionErrorDuration(7, 30)), findsOneWidget);
      expect(_calls().calls(FakeActionRemoteDataSource.createOp), 0);
    });

    testWidgets('a ban says when it takes effect, once triaged', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      FakeCaseSeeding.status(
        Seeding.triage,
        SeededCase.report,
        AdminReportCaseStatus.triaged,
      );
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseActionTypeLabel),
        _l10n.caseActionChoiceBan,
      );
      expect(find.text(_l10n.caseActionNoticeBanTitle), findsOneWidget);
    });

    testWidgets('Cancel closes the dialog, sends nothing and leaves the '
        'case as it was', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseActionTypeLabel),
        _l10n.caseActionChoiceWarn,
      );
      await tester.tap(dialogButton(_l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(openDialog(), findsNothing);
      expect(_calls().calls(FakeActionRemoteDataSource.createOp), 0);
      expect(find.text(_l10n.caseNoActions), findsOneWidget);
    });

    testWidgets('a restored profile photo shows Hidden, then Restored', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.triaged, size: tallContent);
      final hidden = _l10n.caseActionLineInterim(
        CaseActionType.hideProfilePhoto.label(_l10n),
        CaseActionStatus.active.label(_l10n),
      );
      expect(find.textContaining(hidden), findsOneWidget);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionRestoreButton));
      await settleAdmin(tester);
      await tester.tap(dialogButton(_l10n.caseActionRestoreSubmit));
      await settleSlow(tester);
      expect(
        find.textContaining(
          _l10n.caseActionLineInterim(
            CaseActionType.hideProfilePhoto.label(_l10n),
            CaseActionStatus.reverted.label(_l10n),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(CaseActionType.restore.label(_l10n)),
        findsWidgets,
      );
      expect(buttonLabelled(_l10n.caseActionRestoreButton), findsNothing);
    });
  });

  group('the reply form', () {
    testWidgets('Send reply waits until outcome, template and text exist', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      expect(isDisabled(tester, buttonLabelled(_l10n.caseReplySubmit)), isTrue);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      expect(
        isDisabled(tester, buttonLabelled(_l10n.caseReplySubmit)),
        isFalse,
      );
    });

    testWidgets('"Action taken" on a case without an action is refused '
        'before any request and the text is kept', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'Action taken',
      );
      await tester.tap(buttonLabelled(_l10n.caseReplySubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseReplyErrorTitle), findsOneWidget);
      expect(find.text(_l10n.caseReplyErrorActionRequired), findsOneWidget);
      expect(_calls().calls(FakeReplyRemoteDataSource.replyOp), 0);
      expect(find.textContaining('Thank you for your report'), findsWidgets);
    });

    testWidgets('a sent reply is a snackbar and then the reply itself', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      await tester.tap(buttonLabelled(_l10n.caseReplySubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseReplySentSnackbar), findsOneWidget);
      expect(buttonLabelled(_l10n.caseReplySubmit), findsNothing);
      expect(find.text(_l10n.caseNoReply), findsNothing);
    });

    testWidgets('consents are checkboxes: the bad-faith mark shows only with '
        '"No violation found", the group mark only on a group member', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.groupMember, size: tallContent);
      expect(find.text(_l10n.caseReplyGroupLabel), findsOneWidget);
      expect(find.text(_l10n.caseReplyBadFaithLabel), findsNothing);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      expect(find.text(_l10n.caseReplyBadFaithLabel), findsOneWidget);
      expect(find.byType(KezinCheckbox), findsNWidgets(2));
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('a case outside a group has no group checkbox', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      expect(find.text(_l10n.caseReplyGroupLabel), findsNothing);
    });
  });
}
