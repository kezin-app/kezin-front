import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

class _Kind {
  const _Kind(this.name, this.caseId, this.kind);

  final String name;
  final String caseId;
  final ReportCaseKind kind;
}

const _report = _Kind('report', SeededCase.report, ReportCaseKind.report);
const _guest = _Kind(
  'guest complaint',
  SeededCase.guest,
  ReportCaseKind.guestComplaint,
);
const _staff = _Kind(
  'staff case',
  SeededCase.staff,
  ReportCaseKind.staffReport,
);
const _appealDecision = _Kind(
  'appeal of a moderation decision',
  SeededCase.appealDecision,
  ReportCaseKind.appeal,
);
const _appealReply = _Kind(
  'appeal of a reply',
  SeededCase.appealReply,
  ReportCaseKind.appeal,
);
const _objection = _Kind(
  'objection to an automated decision',
  SeededCase.objection,
  ReportCaseKind.appeal,
);
const _reviewPilot = _Kind(
  'pre-publication review (under review)',
  SeededCase.reviewPilot,
  ReportCaseKind.eventReview,
);
const _reviewAlways = _Kind(
  'pre-publication review (always reviewed)',
  SeededCase.reviewAlways,
  ReportCaseKind.eventReview,
);
const _reviewFlagged = _Kind(
  'pre-publication review (auto-approved, flagged)',
  SeededCase.reviewFlagged,
  ReportCaseKind.eventReview,
);
const _agePending = _Kind(
  'age check (running)',
  SeededCase.agePending,
  ReportCaseKind.report,
);
const _ageExpired = _Kind(
  'age check (expired)',
  SeededCase.ageExpired,
  ReportCaseKind.report,
);

const _kinds = [
  _report,
  _guest,
  _staff,
  _appealDecision,
  _appealReply,
  _objection,
  _reviewPilot,
  _reviewAlways,
  _reviewFlagged,
  _agePending,
  _ageExpired,
];

Set<String> _names(List<_Kind> kinds) => {for (final k in kinds) k.name};

const _appeals = [_appealDecision, _appealReply, _objection];
const _reviews = [_reviewPilot, _reviewAlways, _reviewFlagged];

/// What each type of case shows a moderator (BRQ-13 S1 step 3, S2, A4, A7,
/// A10, R3; BRQ-04 S4; BRQ-11 S4).
List<ShownWhen<String>> _rules(AdminModerationLocalizations l10n) => [
  ShownWhen(
    'the case kind',
    brq: 'BRQ-13 S1 step 1, 4.7 case.type',
    when: _names(_kinds),
    finder: () => find.textContaining(
      RegExp(
        [
          for (final k in ReportCaseKind.values) RegExp.escape(k.label(l10n)),
        ].join('|'),
      ),
    ),
  ),
  ShownWhen(
    'the earlier cases of the reporter',
    brq: 'BRQ-13 S1 step 3 (a guest, staff or system case has no reporter)',
    when: _names([
      _report,
      ..._appeals,
      _agePending,
      _ageExpired,
    ]),
    finder: () => find.text(l10n.caseSectionReporterCases),
  ),
  ShownWhen(
    'the earlier cases of the target owner',
    brq: 'BRQ-13 S1 step 3 (a platform target has no owner)',
    when: _names([for (final k in _kinds) if (k != _guest) k]),
    finder: () => find.text(l10n.caseSectionOwnerCases),
  ),
  ShownWhen(
    'the appeal section',
    brq: 'BRQ-13 A4, A10, R1',
    when: _names(_appeals),
    finder: () => find.text(l10n.caseAppealFactSubject),
  ),
  ShownWhen(
    'Decide appeal',
    brq: 'BRQ-13 A10, 4.2',
    when: _names(_appeals),
    finder: () => buttonLabelled(l10n.caseAppealDecideButton),
  ),
  ShownWhen(
    'Open the original case',
    brq: 'BRQ-13 A4 (an automated decision has no original case)',
    when: _names([_appealDecision, _appealReply]),
    finder: () => buttonLabelled(l10n.caseAppealOpenOriginal),
  ),
  ShownWhen(
    'the automated decisions of the appellant',
    brq: 'BRQ-11 S4, AC9',
    when: _names(_appeals),
    finder: () => find.text(l10n.caseAutomatedTitle),
  ),
  ShownWhen(
    'Lift on an automated decision in effect',
    brq: 'BRQ-11 S4, BRQ-13 S3 step 2',
    when: _names(_appeals),
    finder: () => buttonLabelled(l10n.caseAutomatedLift),
  ),
  ShownWhen(
    'the pre-publication review section',
    brq: 'BRQ-13 S1, A1; BRQ-04 S4',
    when: _names([_reviewPilot, _reviewAlways]),
    finder: () => find.text(l10n.caseEventReviewTitle),
  ),
  ShownWhen(
    'the post-publication review section',
    brq: 'BRQ-13 A1, AC4',
    when: _names([_reviewFlagged]),
    finder: () => find.text(l10n.caseEventReviewPostTitle),
  ),
  ShownWhen(
    'Approve event',
    brq: 'BRQ-13 S2 step 1',
    when: _names([_reviewPilot, _reviewAlways]),
    finder: () => buttonLabelled(l10n.caseEventReviewApprove),
  ),
  ShownWhen(
    'Decline event',
    brq: 'BRQ-13 S2 step 1',
    when: _names([_reviewPilot, _reviewAlways]),
    finder: () => buttonLabelled(l10n.caseEventReviewDecline),
  ),
  ShownWhen(
    'Keep published',
    brq: 'BRQ-13 A1, AC4',
    when: _names([_reviewFlagged]),
    finder: () => buttonLabelled(l10n.caseEventReviewKeep),
  ),
  ShownWhen(
    'the "always reviewed" notice',
    brq: 'BRQ-13 R3, AC4',
    when: _names([_reviewAlways]),
    finder: () => find.text(l10n.caseEventReviewAlwaysTitle),
  ),
  ShownWhen(
    'the "auto-approved and flagged" notice',
    brq: 'BRQ-13 A1, 4.6',
    when: _names([_reviewFlagged]),
    finder: () => find.text(l10n.caseEventReviewFlaggedTitle),
  ),
  ShownWhen(
    'the reply form',
    brq: 'BRQ-13 S1 step 5 (reports and guest complaints only)',
    when: _names([_report, _guest, _agePending, _ageExpired]),
    finder: () => buttonLabelled(l10n.caseReplySubmit),
  ),
  ShownWhen(
    'the guest e-mail note on the reply',
    brq: 'BRQ-13 4.3 (a guest complaint is answered by e-mail)',
    when: _names([_guest]),
    finder: () => find.textContaining('guest@example.test'),
  ),
  ShownWhen(
    'Apply action',
    brq: 'BRQ-13 S2 (a platform complaint has nothing to act on)',
    when: _names([for (final k in _kinds) if (k != _guest) k]),
    finder: () => buttonLabelled(l10n.caseActionApplyButton),
  ),
  ShownWhen(
    'Record age check on the running check',
    brq: 'BRQ-13 A7',
    when: _names([_agePending]),
    finder: () => buttonLabelled(l10n.caseAgeCheckButton),
  ),
  ShownWhen(
    'the age check effects (events unpublished, phone flagged)',
    brq: 'BRQ-13 A7',
    when: _names([_agePending, _ageExpired]),
    finder: () => find.text(l10n.caseAgeCheckEffects),
  ),
  ShownWhen(
    'Restore on the suspension (not while the age check runs)',
    brq: 'BRQ-13 A7, A10',
    when: _names([_ageExpired]),
    finder: () => buttonLabelled(l10n.caseActionRestoreButton),
  ),
  ShownWhen(
    'the police report section',
    brq: 'BRQ-13 A9',
    when: _names(_kinds),
    finder: () => find.text(l10n.casePoliceSection),
  ),
  ShownWhen(
    'the timeline',
    brq: 'BRQ-13 R6',
    when: _names(_kinds),
    finder: () => find.text(l10n.caseSectionTimeline),
  ),
];

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    for (final kind in _kinds) {
      testWidgets(
        'a ${kind.name} shows the moderator what its type allows '
        '(${locale.languageCode})',
        (tester) async {
          await startAs(AdminStaffRole.moderator);
          await openCase(tester, kind.caseId, locale: locale);
          expectShownWhen(_rules(l10n), kind.name);
        },
      );
    }
  }

  for (final kind in _kinds) {
    testWidgets('a ${kind.name} gives support no control', (tester) async {
      await startAs(AdminStaffRole.support);
      await openCase(tester, kind.caseId);
      final l10n = l10nOf(const Locale('en'));
      for (final label in [
        l10n.caseAppealDecideButton,
        l10n.caseAutomatedLift,
        l10n.caseEventReviewApprove,
        l10n.caseEventReviewDecline,
        l10n.caseEventReviewKeep,
        l10n.caseAgeCheckButton,
        l10n.caseActionRestoreButton,
        l10n.caseActionApplyButton,
        l10n.casePoliceRecordButton,
        l10n.caseReplySubmit,
      ]) {
        expect(buttonLabelled(label), findsNothing, reason: label);
      }
      // What staff may read stays: the case's own heading.
      expect(find.text(l10n.caseSectionTimeline), findsOneWidget);
    });
  }

  testWidgets('support reads the automated decisions of an appellant '
      'without a Lift button', (tester) async {
    await startAs(AdminStaffRole.support);
    await openCase(tester, SeededCase.objection);
    final l10n = l10nOf(const Locale('en'));
    expect(find.text(l10n.caseAutomatedTitle), findsOneWidget);
    expect(find.textContaining(l10n.caseAutomatedStatusApplied), findsWidgets);
    expect(buttonLabelled(l10n.caseAutomatedLift), findsNothing);
  });
}
