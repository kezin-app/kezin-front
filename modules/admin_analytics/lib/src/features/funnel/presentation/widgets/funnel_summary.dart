import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_figures_section.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/ui_desktop.dart';

/// The sums of the period (BRQ-14 S4, R13): event views, joins,
/// confirmations and attendances, with the per-day table below. The sums are
/// the server's. Counters, not people.
class FunnelSummary extends StatelessWidget {
  const FunnelSummary({
    required this.totals,
    required this.days,
    required this.loading,
    super.key,
  });

  /// Null before the first load.
  final FunnelSteps? totals;
  final List<FunnelDay> days;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    final totals = this.totals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        if (totals != null && days.isNotEmpty)
          AnalyticsFiguresSection(
            title: l10n.funnelTotalsTitle,
            minColumnWidth: 180,
            facts: [
              CaseFact(
                label: l10n.funnelStepView,
                value: format.count(totals.view),
              ),
              CaseFact(
                label: l10n.funnelStepJoin,
                value: format.count(totals.join),
              ),
              CaseFact(
                label: l10n.funnelStepConfirm,
                value: format.count(totals.confirm),
              ),
              CaseFact(
                label: l10n.funnelStepAttend,
                value: format.count(totals.attend),
              ),
            ],
          ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.funnelTableLabel,
          child: DsTable<FunnelDay>(
            rows: days,
            loading: loading,
            empty: DsTableMessage(
              title: l10n.funnelEmptyTitle,
              description: l10n.analyticsEmptyDescription,
            ),
            header: DsTableHeader(
              title: l10n.funnelDaysTitle,
              description: l10n.funnelDaysDescription,
            ),
            columns: [
              DsTableColumn<FunnelDay>(
                label: l10n.analyticsColumnDay,
                width: 200,
                flex: 1,
                cellBuilder: (context, row) =>
                    DsTableCell.text(format.day(row.day)),
              ),
              DsTableColumn<FunnelDay>(
                label: l10n.funnelStepView,
                width: 160,
                alignment: DsTableAlignment.end,
                cellBuilder: (context, row) =>
                    DsTableCell.text(format.count(row.steps.view)),
              ),
              DsTableColumn<FunnelDay>(
                label: l10n.funnelStepJoin,
                width: 160,
                alignment: DsTableAlignment.end,
                cellBuilder: (context, row) =>
                    DsTableCell.text(format.count(row.steps.join)),
              ),
              DsTableColumn<FunnelDay>(
                label: l10n.funnelStepConfirm,
                width: 160,
                alignment: DsTableAlignment.end,
                cellBuilder: (context, row) =>
                    DsTableCell.text(format.count(row.steps.confirm)),
              ),
              DsTableColumn<FunnelDay>(
                label: l10n.funnelStepAttend,
                width: 160,
                alignment: DsTableAlignment.end,
                cellBuilder: (context, row) =>
                    DsTableCell.text(format.count(row.steps.attend)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
