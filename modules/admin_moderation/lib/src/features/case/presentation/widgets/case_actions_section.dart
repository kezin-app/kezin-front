import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The moderation actions already taken on the case: immutable records with
/// no edit or delete (BRQ-13 R6), each with its rule, reason and who made it.
class CaseActionsSection extends StatelessWidget {
  const CaseActionsSection({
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
      title: l10n.caseSectionActions,
      child: KezinCaseTimeline(
        label: l10n.caseActionsLabel,
        emptyLabel: l10n.caseNoActions,
        entries: [
          for (final action in detail.actions)
            KezinCaseTimelineEntry(
              statusLabel: action.isInterim
                  ? l10n.caseActionLineInterim(
                      action.type.label(l10n),
                      action.status.label(l10n),
                    )
                  : l10n.caseActionLine(
                      action.type.label(l10n),
                      action.status.label(l10n),
                    ),
              timeLabel: formatter.dateTime(action.createdAt),
              actorLabel: action.actor?.displayName ?? l10n.caseTimelineSystem,
              detailLabel: _detail(l10n, action),
            ),
        ],
      ),
    );
  }

  static String? _detail(AdminModerationLocalizations l10n, CaseAction action) {
    final rule = action.ruleCode;
    final reason = action.reason;
    if (rule != null && reason != null) {
      return l10n.caseActionDetail(rule, reason);
    }
    return rule ?? reason;
  }
}
