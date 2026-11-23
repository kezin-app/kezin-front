import 'package:design_system/src/common/display/internal/kezin_gallery_carousel.dart';
import 'package:design_system/src/common/display/internal/kezin_gallery_grid.dart';
import 'package:design_system/src/common/display/internal/kezin_gallery_placeholder.dart';
import 'package:design_system/src/common/display/internal/kezin_gallery_tile.dart';
import 'package:design_system/src/common/display/kezin_gallery_image.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/Gallery`.
enum KezinGalleryLayout { grid, carousel }

/// Figma property `Status` of `Shared/Gallery`.
enum KezinGalleryStatus { loaded, loading, empty, error }

/// `Shared/Gallery`: photos in a grid of two columns or in a carousel,
/// filling the width it is given.
///
/// `Status=Loading` shows photo placeholders and is announced as
/// "Loading". `Status=Empty` (also a loaded gallery with no [images]) shows
/// [emptyState] and `Status=Error` shows [errorState]; the gallery adds no
/// texts of its own there. Photos open nothing by themselves: a tap is
/// reported to [onImageTap] with the photo index; a tappable photo
/// without `alt` is named by its position ("2 of 5").
class KezinGallery extends StatelessWidget {
  const KezinGallery({
    required this.images,
    this.layout = KezinGalleryLayout.grid,
    this.status = KezinGalleryStatus.loaded,
    this.emptyState,
    this.errorState,
    this.onImageTap,
    this.initialIndex = 0,
    this.onPageChanged,
    super.key,
  });

  final List<KezinGalleryImage> images;
  final KezinGalleryLayout layout;
  final KezinGalleryStatus status;

  /// Shown for `Status=Empty`, for example a `StateView`.
  final Widget? emptyState;

  /// Shown for `Status=Error`, for example a `StateView` with a retry.
  final Widget? errorState;

  /// Called with the index of the tapped photo; null makes photos static.
  final ValueChanged<int>? onImageTap;

  /// First photo of the carousel, read once when the carousel is created;
  /// later changes are ignored.
  final int initialIndex;

  /// Called with the index of the photo the carousel moved to.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final effective = status == KezinGalleryStatus.loaded && images.isEmpty
        ? KezinGalleryStatus.empty
        : status;
    final onImageTap = this.onImageTap;
    return switch (effective) {
      KezinGalleryStatus.empty => emptyState ?? const SizedBox.shrink(),
      KezinGalleryStatus.error => errorState ?? const SizedBox.shrink(),
      KezinGalleryStatus.loading => Semantics(
        container: true,
        label: context.designL10n.actionLoading,
        child: ExcludeSemantics(
          child: switch (layout) {
            KezinGalleryLayout.grid => const KezinGalleryGrid(
              children: [
                KezinGalleryPlaceholder(height: KezinSize.galleryGridTile),
                KezinGalleryPlaceholder(height: KezinSize.galleryGridTile),
              ],
            ),
            KezinGalleryLayout.carousel => const KezinGalleryPlaceholder(
              height: KezinSize.galleryCarouselImage,
            ),
          },
        ),
      ),
      KezinGalleryStatus.loaded => switch (layout) {
        KezinGalleryLayout.grid => KezinGalleryGrid(
          children: [
            for (final (index, photo) in images.indexed)
              KezinGalleryTile(
                photo: photo,
                height: KezinSize.galleryGridTile,
                fallbackLabel: context.designL10n.galleryCounter(
                  index + 1,
                  images.length,
                ),
                onTap: onImageTap == null ? null : () => onImageTap(index),
              ),
          ],
        ),
        KezinGalleryLayout.carousel => KezinGalleryCarousel(
          photos: images,
          initialIndex: initialIndex,
          onImageTap: onImageTap,
          onPageChanged: onPageChanged,
        ),
      },
    };
  }
}
