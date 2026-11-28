import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The statuses the case went through, in the server's order, with no edit
/// or delete (BRQ-13 R6).
class CaseTimelineSection extends StatelessWidget {
  const CaseTimelineSection({
    required this.detail,
    required this.formatter,
    super.key,
  });

  final CaseDetail detail;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinCaseSection(
      title: l10n.caseSectionTimeline,
      child: KezinCaseTimeline(
        label: l10n.caseTimelineLabel,
        emptyLabel: l10n.caseNoTimeline,
        entries: [
          for (final step in detail.timeline)
            KezinCaseTimelineEntry(
              statusLabel: step.status.label(l10n),
              timeLabel: formatter.dateTime(step.occurredAt),
              actorLabel: step.actor?.displayName ?? l10n.caseTimelineSystem,
            ),
        ],
      ),
    );
  }
}
