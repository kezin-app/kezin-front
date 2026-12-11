import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One opening interval: when it opens and when it closes, and a way to
/// remove it. A closing time before the opening time means after midnight.
class PlaceIntervalRow extends StatelessWidget {
  const PlaceIntervalRow({
    required this.interval,
    required this.label,
    required this.availability,
    required this.onChanged,
    required this.onRemove,
    super.key,
    this.trailing,
  });

  /// Narrow enough for the label of a picker field to sit above its value.
  static const double timeWidth = 128;
  static const double dateWidth = 208;

  final PlaceIntervalEdit interval;

  /// What the row is for, for example the day: the name of the
  /// group for a screen reader.
  final String label;
  final KezinFieldAvailability availability;
  final ValueChanged<PlaceIntervalEdit> onChanged;
  final VoidCallback onRemove;

  /// What follows the row, for example the action that adds another one.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: KezinSpacing.spacing12,
        runSpacing: KezinSpacing.spacing8,
        children: [
          SizedBox(
            width: timeWidth,
            child: KezinTimeField(
              label: l10n.placeFormOpens,
              confirmLabel: l10n.placeFormPickerConfirm,
              placeholder: l10n.placeFormPickerEmptyValue,
              value: interval.opens,
              availability: availability,
              onChanged: (value) => onChanged(interval.copyWith(opens: value)),
            ),
          ),
          SizedBox(
            width: timeWidth,
            child: KezinTimeField(
              label: l10n.placeFormCloses,
              confirmLabel: l10n.placeFormPickerConfirm,
              placeholder: l10n.placeFormPickerEmptyValue,
              value: interval.closes,
              availability: availability,
              onChanged: (value) => onChanged(interval.copyWith(closes: value)),
            ),
          ),
          if (availability == KezinFieldAvailability.enabled)
            KezinIconButton(
              icon: KezinIcons.trash,
              semanticLabel: l10n.placeFormRemoveInterval(label),
              type: KezinButtonType.text,
              size: KezinButtonSize.small,
              onPressed: onRemove,
            ),
          ?trailing,
        ],
      ),
    );
  }
}
