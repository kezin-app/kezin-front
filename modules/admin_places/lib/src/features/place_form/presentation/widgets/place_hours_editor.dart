import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_section.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_interval_row.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The weekly opening hours of a venue: for each day the intervals it is
/// open, or none when it is closed (BRQ-13 S6 step 1).
class PlaceHoursEditor extends StatelessWidget {
  const PlaceHoursEditor({
    required this.controller,
    required this.availability,
    super.key,
    this.errorText,
  });

  final PlaceFormController controller;
  final KezinFieldAvailability availability;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final error = errorText;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.placeFormHoursTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          PlaceFormSubheading(
            title: l10n.placeFormHoursTitle,
            description: l10n.placeFormHoursHelper,
          ),
          for (final day in PlaceWeekday.values)
            PlaceDayHoursRow(
              day: day,
              intervals: controller.days[day] ?? const [],
              availability: availability,
              onChanged: (intervals) => controller.setDay(day, intervals),
            ),
          if (error != null)
            Text(error, style: text.bodySmall?.copyWith(color: scheme.error)),
        ],
      ),
    );
  }
}

/// One day of the week with its intervals and a way to add one.
class PlaceDayHoursRow extends StatelessWidget {
  const PlaceDayHoursRow({
    required this.day,
    required this.intervals,
    required this.availability,
    required this.onChanged,
    super.key,
  });

  static const double _dayWidth = 128;

  final PlaceWeekday day;
  final List<PlaceIntervalEdit> intervals;
  final KezinFieldAvailability availability;
  final ValueChanged<List<PlaceIntervalEdit>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final name = day.label(l10n);
    final add = availability == KezinFieldAvailability.enabled
        ? KezinButton(
            label: l10n.placeFormAddInterval,
            type: KezinButtonType.text,
            size: KezinButtonSize.small,
            expand: false,
            semanticLabel: l10n.placeFormAddIntervalSemantics(name),
            onPressed: () =>
                onChanged([...intervals, const PlaceIntervalEdit()]),
          )
        : null;
    return Row(
      // The day stands on the line of the field labels, or of "Closed".
      crossAxisAlignment: intervals.isEmpty
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing16,
      children: [
        SizedBox(
          width: _dayWidth,
          child: Text(
            name,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        Expanded(
          child: intervals.isEmpty
              ? Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: KezinSpacing.spacing12,
                  children: [
                    Text(
                      l10n.placeFormDayClosed,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    ?add,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KezinSpacing.spacing8,
                  children: [
                    for (var i = 0; i < intervals.length; i++)
                      PlaceIntervalRow(
                        interval: intervals[i],
                        label: name,
                        availability: availability,
                        onChanged: (value) =>
                            onChanged([...intervals]..[i] = value),
                        onRemove: () => onChanged([...intervals]..removeAt(i)),
                        trailing: i == intervals.length - 1 ? add : null,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
