import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_grid.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_location_picker_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The address and the map point of a place (BRQ-13 S6 step 1): the address
/// as text, the point as coordinates, taken from a match of the address
/// search in the `KezinDesktopLocationPicker`.
class PlaceLocationField extends StatelessWidget {
  const PlaceLocationField({
    required this.controller,
    required this.availability,
    super.key,
    this.addressError,
    this.pointError,
  });

  final PlaceFormController controller;
  final KezinFieldAvailability availability;
  final String? addressError;
  final String? pointError;

  Future<void> _pick(BuildContext context) async {
    final location = await PlaceLocationPickerDialog.show(context);
    if (location == null) return;
    controller.setPoint(
      lat: location.latitude,
      lng: location.longitude,
      text: location.address,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final lat = controller.latitude;
    final lng = controller.longitude;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PlaceFormGrid.twoColumns,
            ),
            child: KezinTextField(
              label: l10n.placeFormAddress,
              controller: controller.address,
              maxLength: 300,
              required: true,
              errorText: addressError,
              availability: availability,
            ),
          ),
        ),
        Row(
          spacing: KezinSpacing.spacing16,
          children: [
            if (availability == KezinFieldAvailability.enabled)
              KezinButton(
                label: l10n.placeFormChooseOnMap,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                onPressed: () => _pick(context),
              ),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  lat == null || lng == null
                      ? (pointError ?? l10n.placeFormPointMissing)
                      : l10n.placeFormPoint(
                          lat.toStringAsFixed(5),
                          lng.toStringAsFixed(5),
                        ),
                  style: text.bodyMedium?.copyWith(
                    color: pointError != null
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
