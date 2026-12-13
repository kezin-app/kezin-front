import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appealed_action/appealed_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/appeal_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_appeal_dialog.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_appealed_action.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The appeal of an `appeal` case (BRQ-13 A4, A10, R1; BRQ-11 S4): what is
/// appealed (a case reply, a moderation decision or an automated decision)
/// and who decided it, the appeal text (the target and the maximum decision
/// time are in the head of the page: 10 / 20 days; 2 / 3 working days for an
/// objection to an automated decision) and, for the roles that may act, "Decide
/// appeal". Once decided it shows the outcome. Support reads it with no
/// control. The queue cannot tell an objection from an appeal, so this page
/// calls both an appeal.
class CaseAppealSection extends StatelessWidget {
  const CaseAppealSection({
    required this.opened,
    required this.formatter,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final detail = opened.detail;
    final subject = detail.appealSubject;
    final description = detail.description;
    final outcome = detail.appealOutcome;
    final originalCaseId = subject?.caseId;
    final actionId = subject?.moderationActionId;
    final decidedBy = subject?.decidedBy;
    return KezinCaseSection(
      title: l10n.caseAppealTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          Text(
            description ?? l10n.caseAppealNoText,
            style: text.bodyMedium?.copyWith(
              color: description == null
                  ? scheme.onSurfaceVariant
                  : scheme.onSurface,
            ),
          ),
          KezinCaseFacts(
            facts: [
              if (subject != null) ...[
                KezinCaseFact(
                  label: l10n.caseAppealFactSubject,
                  value: subject.type.label(l10n),
                ),
                KezinCaseFact(
                  label: l10n.caseAppealFactDecidedBy,
                  value: decidedBy?.displayName ?? l10n.caseAppealDecidedByNone,
                ),
              ],
              if (outcome != null)
                KezinCaseFact(
                  label: l10n.caseAppealFactOutcome,
                  value: outcome.label(l10n),
                ),
            ],
          ),
          if (actionId != null)
            BlocProvider(
              key: ValueKey(actionId),
              create: (context) =>
                  sl<AppealedActionBloc>()
                    ..add(AppealedActionRequestedEvent(actionId)),
              child: CaseAppealedAction(
                actionId: actionId,
                formatter: formatter,
                linksCase: originalCaseId == null,
              ),
            ),
          if (originalCaseId != null ||
              (opened.canAct && detail.canDecideAppeal))
            Wrap(
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                if (opened.canAct && detail.canDecideAppeal)
                  KezinButton(
                    label: l10n.caseAppealDecideButton,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => unawaited(
                      CaseAppealDialog.show(context, detail: detail),
                    ),
                  ),
                if (originalCaseId != null)
                  KezinButton(
                    label: l10n.caseAppealOpenOriginal,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => context.openAdminPath(
                      AdminModerationPaths.caseOf(originalCaseId),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
