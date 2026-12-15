import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_seeding.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

/// One state of a case and how the fake server is put in it.
class _Scenario {
  const _Scenario(this.name, this.caseId, this.status, this.seed);

  final String name;
  final String caseId;

  /// The status the page must show.
  final ReportCaseStatus status;
  final void Function() seed;
}

void _none() {}

final _scenarios = <_Scenario>[
  const _Scenario(
    'received',
    SeededCase.report,
    ReportCaseStatus.received,
    _none,
  ),
  const _Scenario(
    'triaged',
    SeededCase.triaged,
    ReportCaseStatus.triaged,
    _none,
  ),
  _Scenario(
    'triaged S1 without an interim measure',
    SeededCase.report,
    ReportCaseStatus.triaged,
    () {
      FakeCaseSeeding.status(
        Seeding.triage,
        SeededCase.report,
        AdminReportCaseStatus.triaged,
        severity: AdminReportSeverity.s1,
      );
    },
  ),
  _Scenario('decided', SeededCase.report, ReportCaseStatus.decided, () {
    FakeCaseSeeding.status(
      Seeding.triage,
      SeededCase.report,
      AdminReportCaseStatus.decided,
    );
  }),
  _Scenario('answered', SeededCase.report, ReportCaseStatus.answered, () {
    FakeCaseSeeding.reply(Seeding.replies, SeededCase.report);
  }),
  _Scenario('closed', SeededCase.report, ReportCaseStatus.closed, () {
    FakeCaseSeeding.status(
      Seeding.triage,
      SeededCase.report,
      AdminReportCaseStatus.closed,
    );
  }),
];

/// What each state of a case allows (BRQ-13 4.6, S1 steps 4-6, S2, A9). The
/// rows list the scenarios (by name) in which the element is shown.
List<ShownWhen<String>> _rules(
  AdminModerationLocalizations l10n,
  ReportCaseStatus status,
) => [
  ShownWhen(
    'the status label',
    brq: 'BRQ-13 4.6',
    when: {for (final s in _scenarios) s.name},
    finder: () => find.text(status.label(l10n)),
  ),
  ShownWhen(
    'the legal deadline',
    brq: 'BRQ-13 R1, NFR-11',
    when: {for (final s in _scenarios) s.name},
    finder: () => find.text(l10n.caseFactLegalDeadline),
  ),
  ShownWhen(
    'the triage section',
    brq: 'BRQ-13 S1 step 4, A5 (severity on any case that is not closed)',
    when: const {
      'received',
      'triaged',
      'triaged S1 without an interim measure',
      'decided',
      'answered',
    },
    finder: () => find.text(l10n.caseSectionTriage),
  ),
  ShownWhen(
    'the interim measure banner',
    brq: 'BRQ-13 S1 step 4, R5',
    when: const {'triaged S1 without an interim measure'},
    finder: () => find.text(l10n.caseInterimBannerTitle),
  ),
  ShownWhen(
    'Apply interim measure on the banner',
    brq: 'BRQ-13 S1 step 4',
    when: const {'triaged S1 without an interim measure'},
    finder: () => buttonLabelled(l10n.caseInterimBannerAction),
  ),
  ShownWhen(
    'Apply action',
    brq: 'BRQ-13 S2 (no action on a closed case)',
    when: const {
      'received',
      'triaged',
      'triaged S1 without an interim measure',
      'decided',
      'answered',
    },
    finder: () => buttonLabelled(l10n.caseActionApplyButton),
  ),
  ShownWhen(
    'the reply form',
    brq: 'BRQ-13 S1 step 5 (a reply to a received, triaged or decided case)',
    when: const {
      'received',
      'triaged',
      'triaged S1 without an interim measure',
      'decided',
    },
    finder: () => buttonLabelled(l10n.caseReplySubmit),
  ),
  ShownWhen(
    'the reply that was sent',
    brq: 'BRQ-13 S1 steps 5-6, 4.6 (Replied)',
    when: const {'answered'},
    finder: () => find.textContaining(l10n.caseReplyVisibleInApp),
  ),
  ShownWhen(
    'the line "no reply sent yet" (no form, no reply)',
    brq: 'BRQ-13 S1 step 5, 4.6',
    when: const {'closed'},
    finder: () => find.text(l10n.caseNoReply),
  ),
  ShownWhen(
    'Record police report',
    brq: 'BRQ-13 A9 (also on a closed case)',
    when: {for (final s in _scenarios) s.name},
    finder: () => buttonLabelled(l10n.casePoliceRecordButton),
  ),
  ShownWhen(
    'Restore on the interim measure in effect',
    brq: 'BRQ-13 A10, A18 (no action on a closed case)',
    when: const {'triaged'},
    finder: () => buttonLabelled(l10n.caseActionRestoreButton),
  ),
];

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    for (final scenario in _scenarios) {
      testWidgets(
        'a ${scenario.name} case shows the moderator what its status allows '
        '(${locale.languageCode})',
        (tester) async {
          await startAs(AdminStaffRole.moderator);
          scenario.seed();
          await openCase(tester, scenario.caseId, locale: locale);
          expectShownWhen(_rules(l10n, scenario.status), scenario.name);
        },
      );
    }
  }

  for (final scenario in _scenarios) {
    testWidgets(
      'a ${scenario.name} case shows the admin the same as the moderator',
      (tester) async {
        await startAs(AdminStaffRole.admin);
        scenario.seed();
        await openCase(tester, scenario.caseId);
        expectShownWhen(
          _rules(l10nOf(const Locale('en')), scenario.status),
          scenario.name,
        );
      },
    );

    testWidgets(
      'a ${scenario.name} case offers support no control at any status',
      (tester) async {
        await startAs(AdminStaffRole.support);
        scenario.seed();
        await openCase(tester, scenario.caseId);
        final l10n = l10nOf(const Locale('en'));
        for (final label in [
          l10n.caseAssignToMe,
          l10n.caseChangeAssignee,
          l10n.caseActionApplyButton,
          l10n.casePoliceRecordButton,
          l10n.caseReplySubmit,
          l10n.caseTriageSubmit,
          l10n.caseActionRestoreButton,
          l10n.caseInterimBannerAction,
        ]) {
          expect(buttonLabelled(label), findsNothing, reason: label);
        }
        // The state itself is still readable.
        expect(find.text(scenario.status.label(l10n)), findsWidgets);
      },
    );
  }

  testWidgets('a closed case keeps the assignment buttons but disables them', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    _scenarios.last.seed();
    await openCase(tester, SeededCase.report);
    final l10n = l10nOf(const Locale('en'));
    expect(isDisabled(tester, buttonLabelled(l10n.caseAssignToMe)), isTrue);
    expect(
      isDisabled(tester, buttonLabelled(l10n.caseChangeAssignee)),
      isTrue,
    );
  });

  testWidgets('an overdue case is marked in red (the deadline is the '
      "server's)", (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.report);
    final l10n = l10nOf(const Locale('en'));
    expect(find.text(l10n.queueDeadlineOverdue), findsWidgets);
    final marker = tester.widget<Text>(
      find.text(l10n.queueDeadlineOverdue).first,
    );
    final scheme = Theme.of(
      tester.element(find.byType(KezinStatusLabel).first),
    ).colorScheme;
    expect(marker.style?.color, scheme.error);
  });

  testWidgets('a case inside its deadline carries no overdue mark', (
    tester,
  ) async {
    await startAs(AdminStaffRole.moderator);
    await openCase(tester, SeededCase.triaged);
    final l10n = l10nOf(const Locale('en'));
    expect(find.text(l10n.queueDeadlineOverdue), findsNothing);
    final heading = tester.widget<Text>(
      find.text(l10n.caseTitle('C-2026-0431')),
    );
    final scheme = Theme.of(
      tester.element(find.byType(KezinStatusLabel).first),
    ).colorScheme;
    expect(heading.style?.color, isNot(scheme.error));
  });
}
