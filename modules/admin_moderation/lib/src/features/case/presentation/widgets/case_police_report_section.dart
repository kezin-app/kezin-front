import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_police_report_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The police reports of the case (BRQ-13 A9, R6; BRQ-11 R5): for a
/// reliably known crime listed in Criminal Code art. 434 the report is made
/// outside the app and its reference and time are recorded here. Each record
/// shows who recorded it and when; there is no edit or delete. "Record
/// police report" is offered to the roles that may act. A case without a
/// record shows a short empty line.
class CasePoliceReportSection extends StatelessWidget {
  const CasePoliceReportSection({
    required this.opened,
    required this.formatter,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = opened.detail;
    return KezinCaseSection(
      title: l10n.casePoliceSection,
      trailing: opened.canAct
          ? KezinButton(
              label: l10n.casePoliceRecordButton,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: () => unawaited(_record(context, detail.caseId)),
            )
          : null,
      child: KezinCaseTimeline(
        label: l10n.casePoliceLabel,
        emptyLabel: l10n.casePoliceNone,
        entries: [
          for (final report in detail.policeReports)
            KezinCaseTimelineEntry(
              statusLabel: l10n.casePoliceEntry(report.reference),
              timeLabel: formatter.dateTime(report.recordedAt),
              actorLabel: report.recordedBy.displayName,
              detailLabel: l10n.casePoliceReportedAt(
                formatter.dateTime(report.reportedAt),
              ),
              detailLabels: [
                if (report.note case final note?) l10n.casePoliceNote(note),
                l10n.casePoliceImmutable,
              ],
            ),
        ],
      ),
    );
  }

  static Future<void> _record(BuildContext context, String caseId) async {
    final recorded = await CasePoliceReportDialog.show(
      context,
      caseId: caseId,
    );
    if (recorded == null || !context.mounted) return;
    final detail = recorded.detail;
    context.read<CaseBloc>().add(
      detail == null ? const CaseRefreshedEvent() : CaseReplacedEvent(detail),
    );
    KezinSnackbar.show(
      context,
      message: context.l10n.casePoliceRecorded,
      tone: KezinSnackbarTone.success,
    );
  }
}
