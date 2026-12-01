import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/presentation/extensions/place_formatter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The date the hours or access information of a place was last confirmed,
/// with the flag "Not confirmed for 90 days" when the server says so (BRQ-13
/// S6 step 2; D-13). The flag is text and an icon as well as a colour.
class PlaceConfirmationCell extends StatelessWidget {
  const PlaceConfirmationCell({required this.place, super.key});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KezinSpacing.spacing8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing4,
        children: [
          Text(
            PlaceFormatter(l10n).confirmation(place),
            style: text.bodyMedium?.copyWith(color: scheme.onSurface),
          ),
          if (place.notChecked90Days)
            KezinStatusLabel(
              label: l10n.placeNotConfirmed90Days,
              tone: KezinStatusTone.warning,
            ),
        ],
      ),
    );
  }
}
