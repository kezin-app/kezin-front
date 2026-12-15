import 'dart:async';

import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_main_step.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_actions_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_appeal_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_automated_decisions_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_event_review_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_header.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_interim_banner.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_interim_dialog.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_overview_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_party_cases_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_police_report_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_reply_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_report_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_staff_report_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_target_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_timeline_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_triage_section.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// An opened case as a page, with the review of its event when it is an
/// `event_review` case: the head, the interim-measure flag of a triaged
/// S1 case, then the case, its triage (for the roles that may), the report, the
/// target as reported, the earlier cases of both parties, the actions, the
/// reply and the timeline (BRQ-13 S1 step 3). Support sees the same page
/// without assignment controls. While a refresh runs the page stays and a
/// progress line shows above it.
class CasePage extends StatelessWidget {
  const CasePage({
    required this.opened,
    required this.loadedAt,
    required this.refreshing,
    this.eventReview,
    super.key,
  });

  final OpenedCase opened;
  final DateTime loadedAt;
  final bool refreshing;

  /// The review of the event, for an `event_review` case.
  final EventReviewState? eventReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = opened.detail;
    final formatter = CaseFormatter(l10n: l10n, now: loadedAt);
    final reporter = detail.reporter;
    final owner = detail.target.owner;
    final mainStep = CaseMainStep.of(opened, review: eventReview?.review);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          CaseHeader(
            detail: detail,
            formatter: formatter,
            actions: [
              KezinButton(
                label: l10n.caseRefresh,
                type: KezinButtonType.text,
                expand: false,
                loading: refreshing,
                onPressed: refreshing
                    ? null
                    : () => context.read<CaseBloc>().add(
                        const CaseRefreshedEvent(),
                      ),
              ),
            ],
          ),
          if (detail.isInterimMeasurePending)
            CaseInterimBanner(
              onApply: opened.canAct
                  ? () => unawaited(CaseInterimFlow.run(context))
                  : null,
            ),
          CaseOverviewSection(opened: opened, formatter: formatter),
          if (opened.canTriage && detail.canSetSeverity)
            CaseTriageSection(
              detail: detail,
              isMainStep: mainStep == CaseMainStep.triage,
            ),
          if (detail.isAppeal)
            CaseAppealSection(opened: opened, formatter: formatter),
          // Each kind shows what it has: why an event is in review, what
          // staff found, or what the reporter sent.
          if (eventReview case final review?)
            CaseEventReviewSection(
              opened: opened,
              formatter: formatter,
              state: review,
            )
          else if (detail.kind == ReportCaseKind.staffReport)
            CaseStaffReportSection(detail: detail)
          else if (detail.kind != ReportCaseKind.eventReview)
            CaseReportSection(
              detail: detail,
              formatter: formatter,
              showDescription: !detail.isAppeal,
            ),
          CaseTargetSection(detail: detail, formatter: formatter),
          if (reporter != null && detail.hasReporter)
            CasePartyCasesSection(
              title: l10n.caseSectionReporterCases,
              tableLabel: l10n.caseListTableLabelReporter,
              history: detail.reporterHistory,
              query: CaseListQuery.reporter(reporter.userId),
              caseId: detail.caseId,
            ),
          if (owner != null)
            CasePartyCasesSection(
              title: l10n.caseSectionOwnerCases,
              tableLabel: l10n.caseListTableLabelOwner,
              history: detail.targetOwnerHistory,
              query: CaseListQuery.targetOwner(owner.userId),
              caseId: detail.caseId,
            ),
          if (detail.isAppeal)
            CaseAutomatedDecisionsSection(
              opened: opened,
              formatter: formatter,
            ),
          CaseActionsSection(
            opened: opened,
            formatter: formatter,
            eventReview: eventReview?.review,
            isMainStep: mainStep == CaseMainStep.applyAction,
          ),
          CasePoliceReportSection(opened: opened, formatter: formatter),
          CaseReplySection(
            opened: opened,
            formatter: formatter,
            isMainStep: mainStep == CaseMainStep.reply,
          ),
          CaseTimelineSection(detail: detail, formatter: formatter),
        ],
      ),
    );
  }
}
