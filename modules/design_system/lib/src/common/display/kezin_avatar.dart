import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Avatar`.
enum KezinAvatarSize {
  /// 32: chips, comments, `Shared/AvatarStack`.
  small(KezinSize.avatar32, KezinSize.avatarIconSmall),

  /// 40: list rows and EventCard.
  medium(KezinSize.avatar40, KezinSize.avatarIconMedium),

  /// 56: participant header.
  large(KezinSize.avatar56, KezinSize.avatarIconLarge),

  /// 80: the main profile avatar.
  extraLarge(KezinSize.avatar80, KezinSize.avatarIconExtraLarge);

  const KezinAvatarSize(this.dimension, this.iconSize);

  /// Diameter of the circle.
  final double dimension;

  /// Size of the `Placeholder Icon`.
  final double iconSize;

  /// Size of the `Badge Slot`.
  double get badgeSlot => switch (this) {
    small || medium => KezinSize.avatarBadgeSlotSmall,
    large || extraLarge => KezinSize.avatarBadgeSlotLarge,
  };
}

/// `Shared/Avatar`: a non-interactive user image, monogram or placeholder
/// in a circle.
///
/// Figma `Content` follows what is given: [image] while it loads
/// successfully, otherwise the initials of [name], otherwise
/// [placeholderIcon]. While the image loads or after it fails, the
/// initials (or the placeholder) show.
///
/// Screen readers read the avatar as an image named [alt], or [name] when
/// [alt] is null; without either it is left out of semantics. A
/// decorative avatar next to a visible name passes [excludeFromSemantics].
/// A tappable avatar is wrapped by its parent, which gives the 48 dp target
/// and the focus ring.
class KezinAvatar extends StatelessWidget {
  const KezinAvatar({
    this.size = KezinAvatarSize.medium,
    this.image,
    this.name,
    this.alt,
    this.placeholderIcon = KezinIcons.person,
    this.showBorder = false,
    this.badge,
    this.loading = false,
    this.progress,
    this.excludeFromSemantics = false,
    super.key,
  });

  final KezinAvatarSize size;

  /// Figma `Image`.
  final ImageProvider? image;

  /// Full name; Figma `Initials` are its first one or two graphemes.
  final String? name;

  /// Figma `Alt`: the accessible name of the avatar.
  final String? alt;

  /// Figma `Placeholder Icon`.
  final KezinIcons placeholderIcon;

  /// Figma `Show Border`: a 1 dp `Outline Variant` stroke inside the
  /// circle.
  final bool showBorder;

  /// Figma `Badge` in the `Badge Slot`; null is `Show Badge=false`. Only
  /// a dot fits the slot; counts are placed by the parent layout.
  final KezinBadge? badge;

  /// Figma `Loading`: a cover with a spinner over the content, announced
  /// as "Loading".
  final bool loading;

  /// Progress of the operation behind [loading], from 0 to 1, drawn as a
  /// determinate ring; null keeps Figma's indeterminate spinner.
  final double? progress;

  final bool excludeFromSemantics;

  /// The initials of [name]: the first grapheme of its first two words, or
  /// the first two graphemes of a single word, upper-cased; empty when
  /// there is no name.
  static String initialsOf(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return parts
        .take(2)
        .map((part) => part.characters.first)
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    assert(
      badge == null || badge.type == KezinBadgeType.dot,
      'Only a dot badge fits the avatar badge slot',
    );
    final scheme = context.kezinColors;
    final initials = initialsOf(name);
    final image = this.image;
    final dimension = size.dimension;

    final Widget fallback = initials.isEmpty
        ? _Placeholder(icon: placeholderIcon, size: size.iconSize)
        : _Initials(initials: initials, size: size);

    Widget body = ClipOval(
      child: SizedBox.square(
        dimension: dimension,
        child: Stack(
          fit: StackFit.expand,
          children: [
            fallback,
            if (image != null)
              Image(
                image: image,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                // Until the first frame the fallback stays visible.
                frameBuilder: (context, child, frame, synchronous) =>
                    frame == null && !synchronous
                    ? const SizedBox.shrink()
                    : child,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            if (loading)
              ColoredBox(
                color: scheme.surfaceContainerHigh,
                child: Center(
                  child: KezinActionSpinner(
                    color: scheme.primary,
                    value: progress?.clamp(0, 1).toDouble(),
                  ),
                ),
              ),
            if (showBorder)
              DecoratedBox(
                decoration: ShapeDecoration(
                  shape: CircleBorder(
                    // Figma stroke 1 inside (`KezinSize.strokeDefault`).
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (badge != null && badge.isVisible) {
      // The root does not clip the badge; the slot sits on the bottom-end
      // edge of the circle.
      body = Stack(
        clipBehavior: Clip.none,
        children: [
          body,
          PositionedDirectional(
            end: KezinSpacing.spacing0,
            bottom: KezinSpacing.spacing0,
            child: SizedBox.square(
              dimension: size.badgeSlot,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  color: scheme.surface,
                ),
                child: Center(child: badge),
              ),
            ),
          ),
        ],
      );
    }

    final label = alt ?? name;
    if (excludeFromSemantics || label == null || label.isEmpty) {
      return ExcludeSemantics(child: body);
    }
    return Semantics(
      image: true,
      label: label,
      value: loading ? context.designL10n.actionLoading : null,
      // The badge adds its meaning after the name.
      child: badge == null ? ExcludeSemantics(child: body) : body,
    );
  }
}

/// Figma `Initials`: `On Primary Container` on `Primary Container`, in the
/// text style of the size; bounded to the circle, so it does not follow
/// the system text scale.
class _Initials extends StatelessWidget {
  const _Initials({required this.initials, required this.size});

  final String initials;
  final KezinAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final style = switch (size) {
      KezinAvatarSize.small => text.labelLarge,
      KezinAvatarSize.medium => text.titleMedium,
      KezinAvatarSize.large => text.headlineSmall,
      KezinAvatarSize.extraLarge => text.headlineLarge,
    };
    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: MediaQuery.withNoTextScaling(
          child: ExcludeSemantics(
            child: Text(
              initials,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: style?.copyWith(color: scheme.onPrimaryContainer),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Placeholder Icon`: `On Surface Variant` on `Surface Container
/// Highest`.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.size});

  final KezinIcons icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: KezinIcon(icon, size: size, color: scheme.onSurfaceVariant),
      ),
    );
  }
}
