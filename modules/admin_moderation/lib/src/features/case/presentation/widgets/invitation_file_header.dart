import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_deadlines_row.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The head of the invitation file: the sender as the page heading, the
/// file's status and the nearest legal deadline of its reports with the
/// server's "Overdue" flag (BRQ-13 S9 step 2, R1, NFR-11). The actions are
/// the caller's.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinAdminPageHeader(
          title: l10n.inviteFileHeading(file.sender.displayName),
          documentTitle: l10n.inviteFileDocumentTitle(
            file.groupId.split('-').first,
          ),
          labels: [KezinStatusLabel(label: file.status.label(l10n))],
          onBack: () => unawaited(context.router.maybePop()),
          actions: actions,
        ),
        CaseDeadlinesRow(
          deadlines: [
            CaseNamedDeadline(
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
