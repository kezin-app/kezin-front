import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The reply sent to the reporter, if any, and until when it can be
/// appealed.
class CaseReplySection extends StatelessWidget {
  const CaseReplySection({
    required this.detail,
    required this.formatter,
    super.key,
  });

  final CaseDetail detail;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final reply = detail.reply;
    final appealUntil = reply?.appealUntil;
    return KezinCaseSection(
      title: l10n.caseSectionReply,
      child: reply == null
          ? Text(
              l10n.caseNoReply,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing8,
              children: [
                Text(
                  reply.text,
                  style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  l10n.caseReplySent(
                    formatter.dateTime(reply.repliedAt),
                    reply.repliedBy.displayName,
                  ),
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (appealUntil != null)
                  Text(
                    l10n.caseReplyAppealUntil(formatter.dateTime(appealUntil)),
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
    );
  }
}
