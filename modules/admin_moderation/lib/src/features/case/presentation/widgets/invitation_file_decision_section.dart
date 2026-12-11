import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_decision_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The decision of the file (BRQ-13 S9 steps 3 to 5): while the file is open,
/// "Decide file" for the roles that may act, and, when the automatic cooldown
/// of the third report is already in effect, a banner saying that "Invitation
/// cooldown" confirms it (A25, AC21). A decided file says so and that a new
/// report opens a new file (A24). Support reads the section with no control.
class InvitationFileDecisionSection extends StatelessWidget {
  const InvitationFileDecisionSection({
    required this.opened,
    required this.formatter,
    super.key,
  });

  final OpenedInvitationFile opened;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final file = opened.file;
    final automated = file.activeAutomatedCooldown;
    return KezinCaseSection(
      title: l10n.inviteFileSectionDecision,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (file.isOpen && automated != null)
            KezinBanner(
              tone: KezinBannerTone.warning,
              title: l10n.inviteFileAutomatedTitle,
              message: l10n.inviteFileAutomatedMessage(
                formatter.dateTime(automated.until),
              ),
            ),
          if (!file.isOpen)
            KezinBanner(title: l10n.inviteFileDecisionDecided)
          else if (!opened.canAct)
            KezinBanner(title: l10n.inviteFileDecisionReadOnly),
          if (file.isOpen && opened.canAct)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: l10n.inviteFileDecideButton,
                size: KezinButtonSize.small,
                expand: false,
                onPressed: () => unawaited(
                  InvitationFileDecisionDialog.show(context, file: file),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
