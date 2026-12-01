import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_formatter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The title of the place form and, for a place that exists, the date its
/// information was last confirmed with the 90-day flag (BRQ-13 S6 step 2).
class PlaceFormHeader extends StatelessWidget {
  const PlaceFormHeader({required this.onBack, super.key, this.place});

  final PlaceDetails? place;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final place = this.place;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        KezinButton(
          label: l10n.placeFormBack,
          type: KezinButtonType.text,
          size: KezinButtonSize.small,
          expand: false,
          leadingIcon: KezinIcons.arrowBack,
          onPressed: onBack,
        ),
        Semantics(
          header: true,
          child: Text(
            place == null ? l10n.placeFormAddTitle : l10n.placeFormEditTitle,
            style: text.headlineSmall?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (place != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KezinSpacing.spacing12,
            runSpacing: KezinSpacing.spacing8,
            children: [
              Text(
                PlaceFormFormatter(l10n).confirmation(place),
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (place.notChecked90Days)
                KezinStatusLabel(
                  label: l10n.placeNotConfirmed90Days,
                  tone: KezinStatusTone.warning,
                ),
            ],
          ),
      ],
    );
  }
}
