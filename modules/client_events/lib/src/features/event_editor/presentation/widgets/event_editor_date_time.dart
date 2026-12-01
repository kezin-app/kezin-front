import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/rules/almaty_time.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The default time of day once only a date was picked.
const _defaultTime = TimeOfDay(hour: 18, minute: 0);

/// One date + time pair (start or end) in Almaty time (BRQ-04 R2). [value] is
/// the UTC instant; changes report the new UTC instant. The time is
/// available once a date is set.
class EventEditorDateTime extends StatelessWidget {
  const EventEditorDateTime({
    required this.dateLabel,
    required this.timeLabel,
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String dateLabel;
  final String timeLabel;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Shown under the time, where the rules point (the end time for AC2).
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = this.value;
    final wall = value == null ? null : toAlmatyWallTime(value);
    final today = toAlmatyWallTime(DateTime.now());
    final first = DateTime(today.year, today.month, today.day);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: KezinDateField(
            label: dateLabel,
            value: wall,
            firstDate: first,
            lastDate: DateTime(first.year + 2, first.month, first.day),
            confirmLabel: l10n.eventEditorPickerConfirm,
            errorText: errorText,
            required: true,
            useRootNavigator: true,
            onChanged: (date) {
              if (date == null) return;
              final time = wall == null
                  ? _defaultTime
                  : TimeOfDay(hour: wall.hour, minute: wall.minute);
              onChanged(_combine(date, time));
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: KezinTimeField(
            label: timeLabel,
            value: wall == null
                ? null
                : TimeOfDay(hour: wall.hour, minute: wall.minute),
            confirmLabel: l10n.eventEditorPickerDone,
            timezoneLabel: l10n.eventEditorTimezone,
            minuteStep: 5,
            required: true,
            useRootNavigator: true,
            availability: wall == null
                ? KezinFieldAvailability.disabled
                : KezinFieldAvailability.enabled,
            onChanged: (time) {
              if (time == null || wall == null) return;
              onChanged(_combine(wall, time));
            },
          ),
        ),
      ],
    );
  }

  static DateTime _combine(DateTime date, TimeOfDay time) => fromAlmatyWallTime(
    DateTime(date.year, date.month, date.day, time.hour, time.minute),
  );
}

/// Digits only, for the number fields of the form.
final List<TextInputFormatter> digitsOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(3),
];
