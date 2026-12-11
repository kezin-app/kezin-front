import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_state_row.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The head of the invitation file: the sender as the page heading, the
/// file's status and the nearest legal deadline of its reports with the
/// server's "Overdue" flag (BRQ-13 S9 step 2, R1, NFR-11). The refresh and
/// back buttons are the caller's.
class InvitationFileHeader extends StatelessWidget {
  const InvitationFileHeader({
    required this.file,
    required this.formatter,
    required this.actions,
    super.key,
  });

  final InvitationFile file;
  final CaseFormatter formatter;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        Row(
          spacing: KezinSpacing.spacing8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.inviteFileHeading(file.sender.displayName),
                  style: context.kezinText.headlineSmall?.copyWith(
                    color: file.isOverdue ? scheme.error : scheme.onSurface,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
        CaseStateRow(
          statusLabel: file.status.label(l10n),
          deadlines: [
            CaseStateDeadline(
              label: l10n.inviteFileFactNearestDue,
              deadline: formatter.deadlineOf(
                file.nearestDueAt,
                overdue: file.isOverdue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
