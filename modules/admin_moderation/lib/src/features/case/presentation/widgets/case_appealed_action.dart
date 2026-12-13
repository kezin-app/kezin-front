import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appealed_action/appealed_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The moderation action an appeal contests: what was done, under which rule,
/// why and when, with the way to its case (BRQ-13 S1 step 3, A4). Needs the
/// `AppealedActionBloc` above it.
class CaseAppealedAction extends StatelessWidget {
  const CaseAppealedAction({
    required this.actionId,
    required this.formatter,
    this.linksCase = true,
    super.key,
  });

  final String actionId;
  final CaseFormatter formatter;

  /// False when the page already links the original case.
  final bool linksCase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<AppealedActionBloc>().state;
    final action = state.action;
    if (state.failure != null) {
      return KezinBanner(
        tone: KezinBannerTone.error,
        title: l10n.caseAppealActionError,
        primaryActionLabel: l10n.caseRetry,
        onPrimaryAction: () => context.read<AppealedActionBloc>().add(
          AppealedActionRequestedEvent(actionId),
        ),
      );
    }
    if (action == null) {
      return KezinProgress(semanticLabel: l10n.caseAppealActionLoading);
    }
    final rule = ModerationRule.byCode(action.ruleCode);
    final reason = action.reason;
    final caseId = action.caseId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinCaseFacts(
          facts: [
            KezinCaseFact(
              label: l10n.caseAppealFactAction,
              value: action.type.label(l10n),
            ),
            if (rule != null)
              KezinCaseFact(
                label: l10n.caseAppealFactRule,
                value: rule.optionLabel(l10n),
              ),
            if (reason != null)
              KezinCaseFact(label: l10n.caseAppealFactReason, value: reason),
            KezinCaseFact(
              label: l10n.caseAppealFactActionDate,
              value: formatter.dateTime(action.createdAt),
            ),
          ],
        ),
        if (linksCase && caseId != null)
          KezinButton(
            label: l10n.caseAppealOpenOriginal,
            type: KezinButtonType.outlined,
            size: KezinButtonSize.small,
            expand: false,
            onPressed: () =>
                context.openAdminPath(AdminModerationPaths.caseOf(caseId)),
          ),
      ],
    );
  }
}
