import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/feedback/internal/kezin_shimmer.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Skeleton`.
enum KezinSkeletonType {
  /// Two 16 dp lines, gap 8, Corner/Small; fills the width.
  text,

  /// A 48 dp circle.
  avatar,

  /// A 128 dp media block (Corner/Large) and two lines of 280 and 208 (at
  /// most the width), gap 8; fills the width.
  card,
}

/// `Shared/Skeleton`: the shape of content that is still loading, in
/// `Surface Container Highest` bones (the card media in `Surface Container
/// High`).
///
/// With [shimmer] a soft band sweeps across the bones; it stops when the
/// platform asks for reduced motion. Wrap a screen of skeletons in a
/// `KezinShimmerScope` so their shimmers move together. The skeleton is
/// decorative and hidden from screen readers: announce the loading state
/// elsewhere (for example with `KezinProgress`) and replace the skeleton
/// with the content or an error when loading ends. Where the width is
/// unbounded, text and card take 280.
class KezinSkeleton extends StatelessWidget {
  const KezinSkeleton({
    this.type = KezinSkeletonType.text,
    this.shimmer = false,
    super.key,
  });

  final KezinSkeletonType type;

  /// The optional runtime shimmer.
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final bones = switch (type) {
      KezinSkeletonType.text => const _BoundedWidth(child: _TextBones()),
      KezinSkeletonType.avatar => const _AvatarBone(),
      KezinSkeletonType.card => const _BoundedWidth(child: _CardBones()),
    };
    return ExcludeSemantics(
      child: shimmer ? KezinShimmer(child: bones) : bones,
    );
  }
}

/// Fills the width; where it is unbounded, the Figma minimum width.
class _BoundedWidth extends StatelessWidget {
  const _BoundedWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => KezinFiniteWidth(
    fallback: KezinSize.skeletonMinWidth,
    child: SizedBox(width: double.infinity, child: child),
  );
}

class _TextBones extends StatelessWidget {
  const _TextBones();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: KezinSpacing.spacing8,
    children: [_Bone(), _Bone()],
  );
}

class _CardBones extends StatelessWidget {
  const _CardBones();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: KezinSpacing.spacing8,
    children: [
      _Bone(
        height: KezinSize.skeletonCardMedia,
        radius: KezinShape.radiusLarge,
        media: true,
      ),
      _Bone(maxWidth: KezinSize.skeletonCardLine),
      _Bone(maxWidth: KezinSize.skeletonCardShortLine),
    ],
  );
}

class _AvatarBone extends StatelessWidget {
  const _AvatarBone();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: KezinSize.skeletonAvatar,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.kezinColors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
    ),
  );
}

/// One bone: [height] high, as wide as the parent allows up to [maxWidth].
class _Bone extends StatelessWidget {
  const _Bone({
    this.height = KezinSize.skeletonBone,
    this.radius = KezinShape.radiusSmall,
    this.maxWidth = double.infinity,
    this.media = false,
  });

  final double height;
  final BorderRadius radius;
  final double maxWidth;

  /// The card media bone, drawn in `Surface Container High`.
  final bool media;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: media
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainerHighest,
            borderRadius: radius,
          ),
        ),
      ),
    );
  }
}
