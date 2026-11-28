import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/case_fixtures.dart';

void main() {
  group('ReplyRules.validate', () {
    test('a complete form has no errors', () {
      expect(
        ReplyRules.validate(
          outcome: CaseOutcome.noViolationFound,
          templateId: 't-1',
          text: 'We reviewed your report.',
        ),
        isEmpty,
      );
    });

    test('a missing outcome, template and text are all reported', () {
      expect(
        ReplyRules.validate(outcome: null, templateId: null, text: '  '),
        {
          ReplyFieldError.outcomeMissing,
          ReplyFieldError.templateMissing,
          ReplyFieldError.textMissing,
        },
      );
    });

    test('a text over the limit is too long', () {
      expect(
        ReplyRules.validate(
          outcome: CaseOutcome.actionTaken,
          templateId: 't-1',
          text: 'a' * (ReplyRules.textMaxLength + 1),
        ),
        {ReplyFieldError.textTooLong},
      );
    });

    test('a placeholder left in the text is reported', () {
      expect(
        ReplyRules.validate(
          outcome: CaseOutcome.actionTaken,
          templateId: 't-1',
          text: 'Dear {name}, we acted.',
        ),
        {ReplyFieldError.placeholderLeft},
      );
    });
  });

  group('ReplyRules.hasActionTaken', () {
    test('no action: false', () {
      expect(ReplyRules.hasActionTaken(caseDetail()), isFalse);
    });

    test('an active action counts', () {
      expect(
        ReplyRules.hasActionTaken(caseDetail(actions: [caseAction()])),
        isTrue,
      );
    });

    test('a reverted action and a restore do not count', () {
      expect(
        ReplyRules.hasActionTaken(
          caseDetail(
            actions: [
              caseAction(status: CaseActionStatus.reverted),
              caseAction(id: 'action-2', type: CaseActionType.restore),
            ],
          ),
        ),
        isFalse,
      );
    });

    test('a scheduled action counts', () {
      expect(
        ReplyRules.hasActionTaken(
          caseDetail(
            actions: [
              caseAction(
                type: CaseActionType.ban,
                status: CaseActionStatus.scheduled,
              ),
            ],
          ),
        ),
        isTrue,
      );
    });
  });

  group('CaseDetail.canReply', () {
    test('a received, triaged or decided report can be answered', () {
      for (final status in [
        ReportCaseStatus.received,
        ReportCaseStatus.triaged,
        ReportCaseStatus.decided,
      ]) {
        expect(caseDetail(status: status).canReply, isTrue, reason: '$status');
      }
    });

    test('an answered, appealed or closed case cannot', () {
      for (final status in [
        ReportCaseStatus.answered,
        ReportCaseStatus.appealed,
        ReportCaseStatus.closed,
      ]) {
        expect(caseDetail(status: status).canReply, isFalse, reason: '$status');
      }
    });

    test('a guest complaint can, an appeal or review cannot', () {
      expect(
        caseDetail(kind: ReportCaseKind.guestComplaint).canReply,
        isTrue,
      );
      expect(caseDetail(kind: ReportCaseKind.appeal).canReply, isFalse);
      expect(caseDetail(kind: ReportCaseKind.eventReview).canReply, isFalse);
      expect(caseDetail(kind: ReportCaseKind.staffReport).canReply, isFalse);
    });
  });

  group('ReplyTemplate', () {
    const action = ReplyTemplate(
      id: 'a',
      title: 'Action',
      body: 'Report {case_number}: action.',
      outcome: CaseOutcome.actionTaken,
    );
    const any = ReplyTemplate(id: 'b', title: 'Short', body: 'Hi');

    test('fits the same outcome, no outcome chosen or none of its own', () {
      expect(action.fits(CaseOutcome.actionTaken), isTrue);
      expect(action.fits(null), isTrue);
      expect(action.fits(CaseOutcome.noViolationFound), isFalse);
      expect(any.fits(CaseOutcome.noViolationFound), isTrue);
    });

    test('fills in the case number', () {
      expect(action.textFor('C-7'), 'Report C-7: action.');
    });
  });
}
