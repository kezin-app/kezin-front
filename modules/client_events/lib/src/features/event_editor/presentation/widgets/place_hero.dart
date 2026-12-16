import 'dart:async';

import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The photos of a place edge to edge at the top of its page: swiped one at
/// a time, with the [kindLabel] pill at the start and the "1 of 5" counter
/// at the end, both above the sheet that covers the bottom
/// [KezinShape.extraLarge] of the hero. A tap opens the photo full screen.
/// A place without photos shows the mountain art.
class PlaceHero extends StatefulWidget {
  const PlaceHero({
    required this.photos,
    required this.title,
    this.kindLabel,
    super.key,
  });

  final List<PlacePhoto> photos;

  /// Names the full screen viewer.
  final String title;

  /// For example "Nature · trail"; null hides the pill.
  final String? kindLabel;

  /// The height of the hero under a status bar of [topInset]: the photo of
  /// the gallery, or the lower mountain art when there is nothing to show.
  static double heightFor({
    required double topInset,
    required bool hasPhotos,
  }) =>
      topInset +
      (hasPhotos ? KezinSize.galleryCarouselImage : KezinSize.coverArt.height) +
      KezinShape.extraLarge;

  @override
  State<PlaceHero> createState() => _PlaceHeroState();
}

class _PlaceHeroState extends State<PlaceHero> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final kindLabel = widget.kindLabel;
    final width = MediaQuery.sizeOf(context).width;
    final images = <KezinGalleryImage>[];
    for (final photo in widget.photos) {
      final provider = placeImage(context, photo.url, logicalWidth: width);
      if (provider != null) {
        images.add(
          KezinGalleryImage(
            image: provider,
            alt: photo.altText ?? widget.title,
          ),
        );
      }
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (images.isEmpty)
          const KezinCoverArt(CoverArtIllustration())
        else
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => _HeroPhoto(
              photo: images[index],
              onTap: () => unawaited(
                KezinImageViewer.show(
                  context,
                  title: widget.title,
                  errorIllustration: StatusIllustration.serverError,
                  images: images,
                  initialIndex: index,
                ),
              ),
            ),
          ),
        const _StatusBarHaze(),
        PositionedDirectional(
          start: KezinSpacing.spacing16,
          end: KezinSpacing.spacing16,
          bottom: KezinShape.extraLarge + KezinSpacing.spacing16,
          child: IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: KezinSpacing.spacing8,
              children: [
                Flexible(
                  child: kindLabel == null || kindLabel.isEmpty
                      ? const SizedBox.shrink()
                      : _HeroPill(label: kindLabel),
                ),
                if (images.length > 1)
                  Semantics(
                    liveRegion: true,
                    child: _HeroPill(
                      label: context.designL10n.galleryCounter(
                        _index + 1,
                        images.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One photo covering the hero; the mountain art when it fails to load.
class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto({required this.photo, required this.onTap});

  final KezinGalleryImage photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => KezinPressable(
    onPressed: onTap,
    shape: KezinShape.shapeNone,
    padding: EdgeInsets.zero,
    child: SizedBox.expand(
      child: ColoredBox(
        color: context.kezinColors.surfaceContainerHigh,
        child: Image(
          image: photo.image,
          fit: BoxFit.cover,
          semanticLabel: photo.alt,
          errorBuilder: (context, error, stackTrace) => Semantics(
            image: true,
            label: photo.alt,
            excludeSemantics: true,
            child: const KezinCoverArt(CoverArtIllustration()),
          ),
        ),
      ),
    ),
  );
}

/// `Surface` fading out under the status bar, so its icons, which follow the
/// theme, stay readable on any photo.
class _StatusBarHaze extends StatelessWidget {
  const _StatusBarHaze();

  /// Figma `Status bar haze`.
  static const double _opacity = 0.7;

  @override
  Widget build(BuildContext context) {
    final surface = context.kezinColors.surface;
    return Align(
      alignment: Alignment.topCenter,
      child: IgnorePointer(
        child: SizedBox(
          width: double.infinity,
          height: MediaQuery.paddingOf(context).top + KezinSize.appBarCompact,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  surface.withValues(alpha: _opacity),
                  surface.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A label on the photo, as the kind pill of `Product/Shared/LocationCard`.
class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.kezinColors.surface,
      shape: KezinShape.shapeFull,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing12,
        vertical: KezinSpacing.spacing4,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.kezinText.labelMedium?.copyWith(
          color: context.kezinColors.onSurface,
        ),
      ),
    ),
  );
}
