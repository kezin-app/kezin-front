import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The period of a screen: one range of days, both inclusive (BRQ-13 S8
/// step 1). Picking a new range reports it at once.
class AnalyticsPeriodField extends StatelessWidget {
  const AnalyticsPeriodField({
    required this.period,
    required this.onChanged,
    this.today,
    super.key,
  });

  final AnalyticsPeriod period;
  final ValueChanged<AnalyticsPeriod> onChanged;

  /// The last day the range may reach; defaults to today.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = today ?? DateTime.now();
    final lastDay = DateTime(last.year, last.month, last.day);
    return KezinDateRangeField(
      label: l10n.analyticsPeriodLabel,
      value: period.isValid
          ? DateTimeRange(start: period.from, end: period.to)
          : null,
      firstDate: DateTime(lastDay.year - 2, lastDay.month, lastDay.day),
      lastDate: period.to.isAfter(lastDay) ? period.to : lastDay,
      applyLabel: l10n.analyticsPeriodApply,
      cancelLabel: l10n.analyticsPeriodCancel,
      onChanged: (range) {
        if (range == null) return;
        onChanged(
          AnalyticsPeriod(
            from: DateTime(
              range.start.year,
              range.start.month,
              range.start.day,
            ),
            to: DateTime(range.end.year, range.end.month, range.end.day),
          ),
        );
      },
    );
  }
}
