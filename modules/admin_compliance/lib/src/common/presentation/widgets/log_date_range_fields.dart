import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The "From" and "To" days of a log filter. A day is chosen with the date
/// picker or typed; the range is checked when the filter is applied.
class LogDateRangeFields extends StatelessWidget {
  const LogDateRangeFields({
    required this.from,
    required this.to,
    required this.onFromChanged,
    required this.onToChanged,
    this.rangeError = false,
    super.key,
  });

  final DateTime? from;
  final DateTime? to;
  final ValueChanged<DateTime?> onFromChanged;
  final ValueChanged<DateTime?> onToChanged;

  /// Whether the range ends before it starts.
  final bool rangeError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final first = DateTime(now.year - 5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinDateField(
          label: l10n.complianceFilterFrom,
          confirmLabel: l10n.complianceFilterSelect,
          value: from,
          firstDate: first,
          lastDate: now,
          clearable: true,
          onChanged: onFromChanged,
        ),
        KezinDateField(
          label: l10n.complianceFilterTo,
          confirmLabel: l10n.complianceFilterSelect,
          value: to,
          firstDate: first,
          lastDate: now,
          clearable: true,
          errorText: rangeError ? l10n.complianceFilterRangeError : null,
          onChanged: onToChanged,
        ),
      ],
    );
  }
}
