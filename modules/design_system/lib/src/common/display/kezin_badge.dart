import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Badge`.
enum KezinBadgeType { dot, count }

/// Figma property `Size` of `Shared/Badge`: Dot 6 / 8, Count at least
/// 16 / 24.
enum KezinBadgeSize { small, medium }

/// Figma property `Tone` of `Shared/Badge`.
enum KezinBadgeTone { neutral, brand, error }

/// `Shared/Badge`: a small non-interactive notification dot or count.
///
/// A count of 0 or less hides the badge; above [maxCount] it shows
/// "99+". The badge adds its count (or, for a dot, [semanticLabel]) to the
/// label of the parent it sits in; give [semanticLabel] the full meaning,
/// for example "123 unread messages", when the visible count is capped.
/// A dot without [semanticLabel] is decorative.
class KezinBadge extends StatelessWidget {
  /// `Type=Dot`.
  const KezinBadge.dot({
    this.size = KezinBadgeSize.medium,
    this.tone = KezinBadgeTone.brand,
    this.semanticLabel,
    super.key,
  }) : type = KezinBadgeType.dot,
       count = 0;

  /// `Type=Count`.
  const KezinBadge.count(
    this.count, {
    this.size = KezinBadgeSize.small,
    this.tone = KezinBadgeTone.error,
    this.semanticLabel,
    super.key,
  }) : type = KezinBadgeType.count;

  /// Highest count shown as a number; larger counts show "99+".
  static const int maxCount = 99;

  final KezinBadgeType type;

  /// Figma `Count`; only for [KezinBadgeType.count].
  final int count;

  final KezinBadgeSize size;
  final KezinBadgeTone tone;

  /// What the badge adds to its parent's accessible label.
  final String? semanticLabel;

  /// Whether the badge draws anything: a dot always, a count above 0.
  /// Parents skip the badge and its gap otherwise.
  bool get isVisible => type == KezinBadgeType.dot || count > 0;

  /// The text a count badge shows: the count, or "99+" above [maxCount].
  static String countText(int count) =>
      count > maxCount ? '$maxCount+' : '$count';

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final small = size == KezinBadgeSize.small;
    final semanticLabel = this.semanticLabel;

    if (type == KezinBadgeType.dot) {
      final dot = SizedBox.square(
        dimension: small ? KezinSize.badgeDotSmall : KezinSize.badgeDotMedium,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: switch (tone) {
              KezinBadgeTone.neutral => scheme.onSurfaceVariant,
              KezinBadgeTone.brand => scheme.primary,
              KezinBadgeTone.error => scheme.error,
            },
          ),
        ),
      );
      return semanticLabel == null
          ? ExcludeSemantics(child: dot)
          : Semantics(label: semanticLabel, child: dot);
    }

    if (count <= 0) return const SizedBox.shrink();
    final (background, foreground) = switch (tone) {
      KezinBadgeTone.neutral => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      KezinBadgeTone.brand => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      KezinBadgeTone.error => (scheme.error, scheme.onError),
    };
    final minSize = small
        ? KezinSize.badgeCountSmall
        : KezinSize.badgeCountMedium;
    final style = small ? text.labelSmall : text.labelMedium;

    return Semantics(
      label: semanticLabel ?? countText(count),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: KezinShape.shapeFull,
              color: background,
            ),
            child: Padding(
              padding: small
                  ? const EdgeInsets.symmetric(
                      horizontal: KezinSpacing.spacing4,
                    )
                  : const EdgeInsets.symmetric(
                      horizontal: KezinSpacing.spacing8,
                      vertical: KezinSpacing.spacing4,
                    ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  countText(count),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: style?.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
