import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_list_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// A case group (duplicate reports on one target, BRQ-13 A3) or an
/// invitation file (S9) as the list of its member cases, each with its
/// reporter, case number and own legal deadline; a row opens that case.
/// Every reporter of the group gets a reply (stated in a note).
class CaseGroupView extends StatelessWidget {
  const CaseGroupView({required this.title, super.key});

  /// "Case group" or "Invitation file".
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<CaseListBloc>().state;
    return Padding(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinBanner(title: l10n.caseGroupNote),
          Expanded(
            child: CaseListView(
              tableLabel: l10n.caseGroupTableLabel,
              emptyTitle: l10n.caseGroupEmptyTitle,
              emptyDescription: l10n.caseGroupEmptyDescription,
              onOpen: (caseId) {
                final contract = AdminCaseRouteContract(caseId: caseId);
                if (context.canOpenAdminRoute(contract)) {
                  context.openAdminRoute(contract);
                }
              },
              header: KezinTableHeader(
                title: title,
                recordCount: state.failure == null ? state.totalItems : null,
                actions: [
                  KezinButton(
                    label: l10n.caseRefresh,
                    type: KezinButtonType.text,
                    onPressed: state.status.isLoading
                        ? null
                        : () => context.read<CaseListBloc>().add(
                            const CaseListRefreshedEvent(),
                          ),
                  ),
                  KezinButton(
                    label: l10n.caseBack,
                    type: KezinButtonType.outlined,
                    onPressed: () => context.router.maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
