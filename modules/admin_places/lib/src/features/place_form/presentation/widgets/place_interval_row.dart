import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One opening interval: when it opens and when it closes, and a way to
/// remove it. A closing time before the opening time means after midnight.
class PlaceIntervalRow extends StatefulWidget {
  const PlaceIntervalRow({
    required this.interval,
    required this.label,
    required this.availability,
    required this.onChanged,
    required this.onRemove,
    super.key,
    this.trailing,
  });

  /// Wide enough for «ЧЧ:ММ» and the clock button.
  static const double timeWidth = 144;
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
  State<PlaceIntervalRow> createState() => _PlaceIntervalRowState();
}

class _PlaceIntervalRowState extends State<PlaceIntervalRow> {
  final FocusNode _closes = FocusNode();

  @override
  void dispose() {
    _closes.dispose();
    super.dispose();
  }

  void _change({TimeOfDay? opens, TimeOfDay? closes}) =>
      widget.onChanged(PlaceIntervalEdit(opens: opens, closes: closes));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final interval = widget.interval;
    final availability = widget.availability;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: KezinSpacing.spacing12,
        runSpacing: KezinSpacing.spacing8,
        children: [
          SizedBox(
            width: PlaceIntervalRow.timeWidth,
            child: KezinTimeField(
              label: l10n.placeFormOpens,
              confirmLabel: l10n.placeFormPickerConfirm,
              value: interval.opens,
              availability: availability,
              onChanged: (value) =>
                  _change(opens: value, closes: interval.closes),
              onCompleted: _closes.requestFocus,
            ),
          ),
          SizedBox(
            width: PlaceIntervalRow.timeWidth,
            child: KezinTimeField(
              label: l10n.placeFormCloses,
              confirmLabel: l10n.placeFormPickerConfirm,
              value: interval.closes,
              availability: availability,
              focusNode: _closes,
              onChanged: (value) =>
                  _change(opens: interval.opens, closes: value),
            ),
          ),
          if (availability == KezinFieldAvailability.enabled)
            KezinIconButton(
              icon: KezinIcons.trash,
              semanticLabel: l10n.placeFormRemoveInterval(widget.label),
              type: KezinButtonType.text,
              onPressed: widget.onRemove,
            ),
          ?widget.trailing,
        ],
      ),
    );
  }
}
