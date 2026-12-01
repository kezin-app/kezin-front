import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_list_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The earlier cases of one party of a case, the reporter or the owner of
/// the target, from `admin_reports_list_cases`; a row opens that case in
/// this same screen (BRQ-13 S1 step 3). The party's counts come with the
/// case. The case itself is left out of the list.
class CasePartyCasesSection extends StatelessWidget {
  const CasePartyCasesSection({
    required this.title,
    required this.tableLabel,
    required this.history,
    required this.query,
    required this.caseId,
    super.key,
  });

  final String title;
  final String tableLabel;
  final CasePartyHistory? history;
  final CaseListQuery query;
  final String caseId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = history;
    return KezinCaseSection(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          if (counts != null)
            KezinCaseFacts(
              facts: [
                KezinCaseFact(
                  label: l10n.caseHistoryFiled,
                  value: context.formatCount(counts.reportsFiled),
                ),
                KezinCaseFact(
                  label: l10n.caseHistoryBadFaith,
                  value: context.formatCount(counts.reportsFiledBadFaith),
                ),
                KezinCaseFact(
                  label: l10n.caseHistoryAgainst,
                  value: context.formatCount(counts.casesAgainst),
                ),
                KezinCaseFact(
                  label: l10n.caseHistoryActions,
                  value: context.formatCount(counts.actionsLast12Months),
                ),
              ],
            ),
          BlocProvider(
            key: ValueKey(query),
            create: (context) =>
                sl<CaseListBloc>()
                  ..add(CaseListStartedEvent(query, excludeCaseId: caseId)),
            child: CaseListView(
              tableLabel: tableLabel,
              emptyTitle: l10n.caseListEmptyTitle,
              emptyDescription: l10n.caseListEmptyDescription,
              onOpen: (caseId) => _open(context, caseId),
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, String caseId) {
    final contract = AdminCaseRouteContract(caseId: caseId);
    if (context.canOpenAdminRoute(contract)) context.openAdminRoute(contract);
  }
}
