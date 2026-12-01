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
  });

  final PlaceIntervalEdit interval;

  /// What the row is for, for example the day: used in the accessible names.
  final String label;
  final KezinFieldAvailability availability;
  final ValueChanged<PlaceIntervalEdit> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: KezinSpacing.spacing12,
      children: [
        SizedBox(
          width: 160,
          child: KezinTimeField(
            label: l10n.placeFormOpens(label),
            confirmLabel: l10n.placeFormPickerConfirm,
            value: interval.opens,
            availability: availability,
            onChanged: (value) => onChanged(interval.copyWith(opens: value)),
          ),
        ),
        SizedBox(
          width: 160,
          child: KezinTimeField(
            label: l10n.placeFormCloses(label),
            confirmLabel: l10n.placeFormPickerConfirm,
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
      ],
    );
  }
}
