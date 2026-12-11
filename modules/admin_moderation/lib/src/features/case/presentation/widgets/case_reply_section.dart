import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_readable_width.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_reply_form.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The reply to the reporter: the reply sent, with the date until it can be
/// appealed and where the reporter reads it, or, for the roles that may
/// reply and a case that can still be answered, the reply form (BRQ-13 S1
/// steps 5-6). Support sees only what was sent.
class CaseReplySection extends StatelessWidget {
  const CaseReplySection({
    required this.opened,
    required this.formatter,
    this.isMainStep = true,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  /// Whether this is the next step of the case: its button is filled.
  final bool isMainStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final detail = opened.detail;
    final reply = detail.reply;
    final appealUntil = reply?.appealUntil;
    final email = detail.reporterEmail;
    final byEmail = detail.kind == ReportCaseKind.guestComplaint;
    return KezinCaseSection(
      title: l10n.caseSectionReply,
      child: ModerationReadableWidth(
        child: reply == null
            ? opened.canAct && detail.canReply
                  ? CaseReplyForm(detail: detail, isMainStep: isMainStep)
                  : Text(
                      l10n.caseNoReply,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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
                      l10n.caseReplyAppealUntil(
                        formatter.dateTime(appealUntil),
                      ),
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    byEmail
                        ? (email == null
                              ? l10n.caseReplySentByEmailNoAddress
                              : l10n.caseReplySentByEmail(email))
                        : l10n.caseReplyVisibleInApp,
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
