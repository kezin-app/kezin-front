import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_labels_x.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_period_field.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The filters of the funnel: period, platform, category and event type
/// (BRQ-14 S4).
/// Clearing a field shows all.
class FunnelFiltersBar extends StatelessWidget {
  const FunnelFiltersBar({
    required this.period,
    required this.onPeriodChanged,
    required this.filters,
    required this.onChanged,
    super.key,
  });

  final AnalyticsPeriod period;
  final ValueChanged<AnalyticsPeriod> onPeriodChanged;
  final FunnelFilters filters;
  final ValueChanged<FunnelFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = context
        .select<AnalyticsCategoriesBloc, List<AnalyticsCategory>>(
          (bloc) => bloc.state.categories,
        );
    return KezinFilterRow(
      filters: [
        AnalyticsPeriodField(period: period, onChanged: onPeriodChanged),
        KezinSelectField<AnalyticsPlatform>(
          label: l10n.analyticsFilterPlatform,
          placeholder: l10n.analyticsFilterAll,
          clearable: true,
          value: filters.platform,
          options: [
            for (final platform in AnalyticsPlatform.values)
              KezinSelectOption(value: platform, label: platform.label(l10n)),
          ],
          onChanged: (value) => onChanged(
            filters.copyWith(platform: value, clearPlatform: value == null),
          ),
        ),
        KezinSelectField<String>(
          label: l10n.analyticsFilterCategory,
          placeholder: l10n.analyticsFilterAll,
          clearable: true,
          value: filters.categoryId,
          options: [
            for (final category in categories)
              KezinSelectOption(value: category.id, label: category.name),
          ],
          onChanged: (value) => onChanged(
            filters.copyWith(categoryId: value, clearCategory: value == null),
          ),
        ),
        KezinSelectField<AnalyticsEventType>(
          label: l10n.analyticsFilterEventType,
          placeholder: l10n.analyticsFilterAll,
          clearable: true,
          value: filters.eventType,
          options: [
            for (final type in AnalyticsEventType.values)
              KezinSelectOption(value: type, label: type.label(l10n)),
          ],
          onChanged: (value) => onChanged(
            filters.copyWith(eventType: value, clearEventType: value == null),
          ),
        ),
      ],
    );
  }
}
