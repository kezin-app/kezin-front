import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file/invitation_file_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_decision_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_header.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_history_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_overview_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_reports_section.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_restrictions_section.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// An opened invitation file as a page (BRQ-13 S9): the head, the sender,
/// the sender's invitation history and earlier restrictions, every report
/// with its own deadline and the decision. Support sees the same page
/// without the decision control. While a refresh runs the page stays and a
/// progress line shows above it.
class InvitationFilePage extends StatelessWidget {
  const InvitationFilePage({
    required this.opened,
    required this.loadedAt,
    required this.refreshing,
    super.key,
  });

  final OpenedInvitationFile opened;
  final DateTime loadedAt;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final file = opened.file;
    final formatter = CaseFormatter(l10n: l10n, now: loadedAt);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              if (refreshing) KezinProgress(semanticLabel: l10n.caseLoading),
              InvitationFileHeader(
                file: file,
                formatter: formatter,
                actions: [
                  KezinButton(
                    label: l10n.caseRefresh,
                    type: KezinButtonType.text,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: refreshing
                        ? null
                        : () => context.read<InvitationFileBloc>().add(
                            const InvitationFileRefreshedEvent(),
                          ),
                  ),
                  KezinButton(
                    label: l10n.caseBack,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => context.router.maybePop(),
                  ),
                ],
              ),
              InvitationFileOverviewSection(file: file, formatter: formatter),
              InvitationFileDecisionSection(
                opened: opened,
                formatter: formatter,
              ),
              InvitationFileReportsSection(
                reports: file.reports,
                now: loadedAt,
              ),
              InvitationFileHistorySection(
                history: file.history,
                formatter: formatter,
              ),
              InvitationFileRestrictionsSection(
                actions: file.earlierRestrictions,
                formatter: formatter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
