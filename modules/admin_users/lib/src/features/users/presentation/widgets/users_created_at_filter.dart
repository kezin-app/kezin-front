import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The created-at row of the users filters: a `KezinDateRangeField`
/// picker. A chosen period is reported as the start of its first day and
/// the end of its last day (local time); clearing reports nulls. A filter
/// with only one bound, or with bounds in reverse order, is shown as
/// stored ("from 12.11.2026", "until …") and can be cleared or replaced.
class UsersCreatedAtFilter extends StatelessWidget {
  const UsersCreatedAtFilter({
    required this.from,
    required this.to,
    required this.onChanged,
    this.today,
    super.key,
  });

  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime? from, DateTime? to) onChanged;

  /// The last day that can be chosen; defaults to the device date.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DateFormat.yMd(Localizations.localeOf(context).toString());
    final from = this.from?.toLocal();
    final to = this.to?.toLocal();

    DateTimeRange? range;
    String? label;
    if (from != null && to != null) {
      if (to.isBefore(from)) {
        label = l10n.usersCreatedAtRange(
          format.format(from),
          format.format(to),
        );
      } else {
        range = DateTimeRange(start: _startOfDay(from), end: _startOfDay(to));
      }
    } else if (from != null) {
      label = l10n.usersCreatedAtFrom(format.format(from));
    } else if (to != null) {
      label = l10n.usersCreatedAtUntil(format.format(to));
    }

    return KezinDateRangeField(
      label: l10n.usersColumnCreatedAt,
      value: range,
      valueLabel: label,
      placeholder: l10n.usersCreatedAtFilterAll,
      firstDate: DateTime(2020),
      lastDate: today ?? DateTime.now(),
      applyLabel: l10n.usersFiltersApply,
      cancelLabel: l10n.usersFiltersCancel,
      clearable: true,
      onChanged: (range) => range == null
          ? onChanged(null, null)
          : onChanged(_startOfDay(range.start), _endOfDay(range.end)),
    );
  }

  static DateTime _startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _endOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
}
