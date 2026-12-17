import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_text_trio.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One photo of the place: the image, whether it is the cover, its position,
/// the alt text in Russian, Kazakh and English, and the ways to move it up or
/// down and remove it. The move buttons are the keyboard way to order the
/// photos; the handle is the pointer way.
class PlacePhotoRow extends StatelessWidget {
  const PlacePhotoRow({
    required this.photo,
    required this.index,
    required this.count,
    required this.availability,
    required this.onMove,
    required this.onRemove,
    super.key,
    this.altError,
    this.dragHandle,
  });

  final PlacePhotoEdit photo;

  /// The 0-based position; the photo at 0 is the cover.
  final int index;
  final int count;
  final DsFieldAvailability availability;

  /// Moves the photo to the position given.
  final ValueChanged<int> onMove;
  final VoidCallback onRemove;
  final String? altError;

  /// The pointer handle that drags the row; null when the order is fixed.
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.dsText;
    final scheme = context.dsColors;
    final editable = availability == DsFieldAvailability.enabled;
    final position = index + 1;
    final url = photo.imageUrl;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.placeFormPhotoPosition(position, count),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DsSpacing.spacing16,
        children: [
          ?dragHandle,
          SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing8,
              children: [
                DsImage(
                  image: resolveMediaImage(url),
                  alt: photo.altText.ru.text,
                  ratio: DsImageRatio.threeTwo,
                ),
                Text(
                  index == 0
                      ? l10n.placeFormPhotoCover
                      : l10n.placeFormPhotoPosition(position, count),
                  style: text.labelLarge?.copyWith(
                    color: index == 0
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PlaceTextTrio(
              label: l10n.placeFormPhotoAlt,
              controllers: photo.altText,
              maxLength: 120,
              required: true,
              columns: 1,
              availability: availability,
              errorText: altError,
              helperText: l10n.placeFormPhotoAltHelper,
            ),
          ),
          if (editable)
            Column(
              spacing: DsSpacing.spacing8,
              children: [
                DsIconButton(
                  icon: DsIcons.expandLess,
                  semanticLabel: l10n.placeFormPhotoMoveUp(position),
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  onPressed: index == 0 ? null : () => onMove(index - 1),
                ),
                DsIconButton(
                  icon: DsIcons.expandMore,
                  semanticLabel: l10n.placeFormPhotoMoveDown(position),
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  onPressed: index == count - 1
                      ? null
                      : () => onMove(index + 1),
                ),
                DsIconButton(
                  icon: DsIcons.trash,
                  semanticLabel: l10n.placeFormPhotoRemove(position),
                  type: DsButtonType.text,
                  size: DsButtonSize.small,
                  onPressed: onRemove,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
