import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_labels_x.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/presentation/extensions/metrics_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The filters of the per-event tables: event type, category and recording
/// status (BRQ-13 S8 step 2). Choosing one reports the new filters at once;
/// clearing a field shows all.
class MetricsFiltersBar extends StatelessWidget {
  const MetricsFiltersBar({
    required this.filters,
    required this.onChanged,
    super.key,
  });

  final MetricsFilters filters;
  final ValueChanged<MetricsFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = context
        .select<AnalyticsCategoriesBloc, List<AnalyticsCategory>>(
          (bloc) => bloc.state.categories,
        );
    return Wrap(
      spacing: KezinSpacing.spacing16,
      runSpacing: KezinSpacing.spacing16,
      children: [
        SizedBox(
          width: 220,
          child: KezinSelectField<AnalyticsEventType>(
            label: l10n.metricsFilterType,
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
        ),
        SizedBox(
          width: 220,
          child: KezinSelectField<String>(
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
        ),
        SizedBox(
          width: 220,
          child: KezinSelectField<MetricsRecordingStatus>(
            label: l10n.metricsFilterRecording,
            placeholder: l10n.analyticsFilterAll,
            clearable: true,
            value: filters.recordingStatus,
            options: [
              for (final status in MetricsRecordingStatus.values)
                KezinSelectOption(value: status, label: status.label(l10n)),
            ],
            onChanged: (value) => onChanged(
              filters.copyWith(
                recordingStatus: value,
                clearRecordingStatus: value == null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
