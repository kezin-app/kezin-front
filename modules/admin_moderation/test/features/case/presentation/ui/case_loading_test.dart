import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_age_check_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_appeal_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_police_report_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

const _fail = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

AdminModerationLocalizations get _l10n => l10nOf(const Locale('en'));

String _rule(String code) =>
    ModerationRule.all.firstWhere((r) => r.code == code).optionLabel(_l10n);

Future<void> _fillAction(
  WidgetTester tester, {
  required String type,
}) async {
  await choose(tester, selectField(_l10n.caseActionTypeLabel), type);
  await choose(tester, selectField(_l10n.caseActionRuleLabel), _rule('R6'));
  await tester.enterText(
    dialogTextArea(0),
    'The organizer harassed a participant.',
  );
  await tester.pump();
}

/// Every action button of the case page, on the screen's real blocs and
/// fakes: the loading state sits on the button that started the request and
/// nowhere else (CLAUDE.md, Design; BRQ-13 S1, S2, S9, A7, A9, A10).
void main() {
  testWidgets('Assign to me loads on its button', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.report, size: tallContent);
    await expectLoads(
      tester,
      button: buttonLabelled(_l10n.caseAssignToMe),
      operation: FakeCaseRemoteDataSource.assignOp,
    );
  });

  testWidgets('Assign to me failing loads on its button, ', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.report, size: tallContent);
    await expectLoads(
      tester,
      button: buttonLabelled(_l10n.caseAssignToMe),
      operation: FakeCaseRemoteDataSource.assignOp,
      failWith: _fail,
    );
  });

  testWidgets('Set severity loads on its button', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.report, size: tallContent);
    await tester.tap(find.widgetWithText(KezinRadio<ReportSeverity>, 'S2'));
    await tester.pump();
    await expectLoads(
      tester,
      button: buttonLabelled(_l10n.caseTriageSubmit),
      operation: FakeCaseRemoteDataSource.triageOp,
    );
  });

  testWidgets('Set severity failing loads on its button', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.report, size: tallContent);
    await tester.tap(find.widgetWithText(KezinRadio<ReportSeverity>, 'S2'));
    await tester.pump();
    await expectLoads(
      tester,
      button: buttonLabelled(_l10n.caseTriageSubmit),
      operation: FakeCaseRemoteDataSource.triageOp,
      failWith: _fail,
    );
  });

  for (final failing in [false, true]) {
    final suffix = failing ? ' failing' : '';

    testWidgets('Unassign$suffix loads on the menu button', (tester) async {
      await startAs(AdminStaffRole.admin);
      await openCase(tester, SeededCase.triaged, size: tallContent);
      await expectAssigneeChoiceLoads(
        tester,
        item: _l10n.caseUnassign,
        operation: FakeCaseRemoteDataSource.assignOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Apply (action dialog)$suffix loads on its button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionApplyButton));
      await settleAdmin(tester);
      await _fillAction(
        tester,
        type: _l10n.caseActionChoiceHideContent,
      );
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseActionSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Restore (dialog)$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.triaged, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseActionRestoreButton));
      await settleAdmin(tester);
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseActionRestoreSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Send reply$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      await expectLoads(
        tester,
        button: buttonLabelled(_l10n.caseReplySubmit),
        operation: FakeReplyRemoteDataSource.replyOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Record report (police)$suffix loads on its button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.casePoliceRecordButton));
      await settleAdmin(tester);
      await tester.enterText(
        find
            .descendant(
              of: openDialog(),
              matching: find.byType(EditableText),
            )
            .first,
        'KUI-123',
      );
      await tester.pump();
      await expectLoads(
        tester,
        button: dialogButton(_l10n.casePoliceSubmit),
        operation: FakePoliceReportRemoteDataSource.recordOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Record outcome (age check)$suffix loads on its button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.agePending, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseAgeCheckButton));
      await settleAdmin(tester);
      await choose(
        tester,
        selectField(_l10n.caseAgeCheckOutcomeLabel),
        _l10n.caseAgeCheckRefuted,
      );
      await choose(tester, selectField(_l10n.caseActionRuleLabel), _rule('R2'));
      await tester.enterText(dialogTextArea(0), 'The documents were shown.');
      await tester.pump();
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseAgeCheckSubmit),
        operation: FakeAgeCheckRemoteDataSource.resolveOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Send decision (appeal)$suffix loads on its button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.appealDecision, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseAppealDecideButton));
      await settleAdmin(tester);
      await tester.tap(
        find.descendant(
          of: openDialog(),
          matching: find.text(_l10n.caseAppealOutcomeUpheld),
        ),
      );
      await tester.pump();
      await choose(tester, selectField(_l10n.caseActionRuleLabel), _rule('R6'));
      await tester.enterText(dialogTextArea(0), 'The photo is theirs.');
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'Appeal upheld',
      );
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseAppealSubmit),
        operation: FakeAppealRemoteDataSource.decideOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Lift decision (automated)$suffix loads on its button', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.objection, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseAutomatedLift).first);
      await settleAdmin(tester);
      await choose(tester, selectField(_l10n.caseActionRuleLabel), _rule('R6'));
      await tester.enterText(dialogTextArea(0), 'The count was wrong.');
      await tester.pump();
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseAutomatedLiftSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Approve event$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.reviewPilot, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseEventReviewApprove));
      await settleAdmin(tester);
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseEventReviewApproveSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Decline event$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.reviewPilot, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseEventReviewDecline));
      await settleAdmin(tester);
      await choose(tester, selectField(_l10n.caseActionRuleLabel), _rule('P1'));
      await tester.enterText(dialogTextArea(0), 'The event breaks the rules.');
      await tester.pump();
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseEventReviewDeclineSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Keep published$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.reviewFlagged, size: tallContent);
      await tapVisible(tester, buttonLabelled(_l10n.caseEventReviewKeep));
      await settleAdmin(tester);
      await expectLoads(
        tester,
        button: dialogButton(_l10n.caseEventReviewKeepSubmit),
        operation: FakeActionRemoteDataSource.createOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Refresh$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openCase(tester, SeededCase.report, size: tallContent);
      await expectLoads(
        tester,
        button: buttonLabelled(_l10n.caseRefresh),
        operation: FakeCaseRemoteDataSource.getOp,
        failWith: failing ? _fail : null,
      );
    });
  }
}
