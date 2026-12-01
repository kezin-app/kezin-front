import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_failure_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_labels_x.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_pagination.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/extensions/funnel_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The daily anonymous counters (BRQ-14 S4 step 3, 4.7): day, event name,
/// platform, app version, screen, category, event type and count, sortable
/// by day and count. Aggregates only: no name, phone number, user id or
/// device id exists in a row (BRQ-13 R14).
class CountersTable extends StatelessWidget {
  const CountersTable({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    final bloc = context.read<CountersBloc>();
    final state = context.watch<CountersBloc>().state;
    final categories = context.watch<AnalyticsCategoriesBloc>().state;
    final failure = state.failure;
    final loading = state.status.isLoading;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.countersTableLabel,
      child: KezinTable<Counter>(
        rows: state.items,
        loading: loading,
        empty: KezinTableMessage(
          title: l10n.countersEmptyTitle,
          description: l10n.analyticsEmptyDescription,
        ),
        error: failure == null
            ? null
            : KezinTableMessage(
                title: failure.title(l10n),
                description: failure.message(l10n),
                actionLabel: l10n.analyticsRetry,
                onAction: () => bloc.add(const CountersRefreshedEvent()),
              ),
        sortColumnIndex: state.sortKey == CounterSortKey.day ? 0 : 7,
        sortAscending: state.ascending,
        pagination: state.totalPages <= 1
            ? null
            : AnalyticsPagination(
                page: state.page,
                totalPages: state.totalPages,
                onChanged: (page) => bloc.add(CountersPageChangedEvent(page)),
              ),
        header: KezinTableHeader(
          title: l10n.countersTitle,
          description: l10n.countersDescription,
          recordCount: failure == null ? state.totalItems : null,
          filters: [
            SizedBox(
              width: 220,
              child: KezinSelectField<CounterName>(
                label: l10n.countersFilterName,
                placeholder: l10n.analyticsFilterAll,
                clearable: true,
                value: state.filters.name,
                options: [
                  for (final name in CounterName.values)
                    KezinSelectOption(value: name, label: name.label(l10n)),
                ],
                onChanged: (value) => bloc.add(
                  CountersFiltersChangedEvent(
                    state.filters.copyWith(
                      name: value,
                      clearName: value == null,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 200,
              child: KezinSelectField<AnalyticsPlatform>(
                label: l10n.analyticsFilterPlatform,
                placeholder: l10n.analyticsFilterAll,
                clearable: true,
                value: state.filters.platform,
                options: [
                  for (final platform in AnalyticsPlatform.values)
                    KezinSelectOption(
                      value: platform,
                      label: platform.label(l10n),
                    ),
                ],
                onChanged: (value) => bloc.add(
                  CountersFiltersChangedEvent(
                    state.filters.copyWith(
                      platform: value,
                      clearPlatform: value == null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        columns: [
          KezinTableColumn<Counter>(
            label: l10n.analyticsColumnDay,
            width: 176,
            onSort: () =>
                bloc.add(const CountersSortChangedEvent(CounterSortKey.day)),
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.dateString(row.day)),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnName,
            width: 176,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.name.label(l10n)),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnPlatform,
            width: 120,
            cellBuilder: (context, row) => KezinTableCell.text(
              row.platform?.label(l10n) ?? l10n.analyticsNone,
            ),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnAppVersion,
            width: 128,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.appVersion ?? l10n.analyticsNone),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnScreen,
            width: 144,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.screen ?? l10n.analyticsNone),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnCategory,
            width: 144,
            cellBuilder: (context, row) => KezinTableCell.text(
              categories.nameOf(row.categoryId) ??
                  row.categoryId ??
                  l10n.analyticsNone,
            ),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnEventType,
            width: 128,
            cellBuilder: (context, row) => KezinTableCell.text(
              row.eventType?.label(l10n) ?? l10n.analyticsNone,
            ),
          ),
          KezinTableColumn<Counter>(
            label: l10n.countersColumnCount,
            width: 128,
            flex: 1,
            alignment: KezinTableAlignment.end,
            onSort: () =>
                bloc.add(const CountersSortChangedEvent(CounterSortKey.count)),
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.count(row.count)),
          ),
        ],
      ),
    );
  }
}
