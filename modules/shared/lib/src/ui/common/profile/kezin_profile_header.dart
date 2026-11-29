import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/localization/shared_localization_context_x.dart';
import 'package:shared/src/ui/common/internal/kezin_overscroll_pin.dart';
import 'package:shared/src/ui/common/internal/kezin_product_fallback_width.dart';

/// Figma `View` of `Product/Shared/ProfileHeader`.
enum KezinProfileView {
  /// Someone else's profile: Back and More on the cover.
  other,

  /// The user's own profile: cover action, Settings, camera badge, Edit.
  own,
}

/// Figma `Upload` of `Product/Shared/ProfileHeader` (own view only).
enum KezinProfileUpload {
  none,

  /// The avatar shows its loading state.
  avatar,

  /// The cover is dimmed (`Scrim` 32 %) with a linear progress at its
  /// bottom; the cover action is disabled.
  cover,
}

/// `Product/Shared/ProfileHeader`: the top of a profile (BRQ-02 S1, S9).
///
/// Column gap 12: the cover (3 : 1, the crop of BRQ-02 R12 — Figma draws
/// 440 × 200; [cover] photo on `Surface Container High`, or the default
/// mountain art `KezinCoverArt`, also when the photo fails) with a row of
/// actions at 12 · 16 — Other: Back and More; Own: the `Button/Secondary`
/// Small [coverActionLabel] and Settings (icon buttons Text on the default
/// cover, Secondary on a photo) — and the avatar row reaching a fifth of
/// the cover height into it (Figma 40 of 200): an 88 `Surface` ring around
/// `Shared/Avatar` Extra Large, the 28 `Primary` camera badge (Own) and the
/// `Button/Outlined` Small [editLabel] at the end (Own); then the identity
/// column (padding 0 · 16, gap 4): [name] (`headline/medium`) with the
/// [commercialLabel] status label (BRQ-02 R9) and [meta] (`body/medium`,
/// `On Surface Variant`).
///
/// In the own view the avatar ([onAvatarTap]) and the cover ([onCoverTap])
/// open the photo actions (BRQ-02 R14); in the other view the avatar opens
/// the photo itself (BRQ-02 S9.6). The cover itself reacts to pointers
/// only; keyboard and screen-reader users reach the same action through
/// the cover-action button, so pass [coverActionLabel] with [onCoverTap].
/// Each part is inert while its photo uploads; the cover upload progress
/// runs along the bottom of the cover past the avatar. Phone, age, exact
/// location and reliability never go in [meta] (BRQ-02 R1). An empty
/// [commercialLabel] hides like null. Without a width bound the header
/// takes the Figma 440.
///
/// While the scroll view above is pulled past its start (pull to refresh),
/// the cover and the avatar stay in place and the identity column moves
/// down; [coverExtent] is the height of the cover, the line the refresh
/// spinner slides out of (the indicator's `edgeOffset`). [refreshing] opens
/// a gap below it for the refresh spinner.
class KezinProfileHeader extends StatelessWidget {
  const KezinProfileHeader({
    required this.name,
    this.view = KezinProfileView.other,
    this.meta,
    this.commercialLabel,
    this.avatar,
    this.cover,
    this.coverAlt,
    this.upload = KezinProfileUpload.none,
    this.uploadProgress,
    this.coverActionLabel,
    this.onCoverTap,
    this.onAvatarTap,
    this.editLabel,
    this.onEdit,
    this.onSettings,
    this.onBack,
    this.onMore,
    this.refreshing = false,
    super.key,
  });

  /// Height of the cover for a header [width] wide: the line the refresh
  /// spinner slides out of while the page is pulled down.
  static double coverExtent(double width) =>
      width / KezinSize.profileCoverAspect;

  /// Room under the cover and avatar for the refresh spinner.
  static const double refreshGap = KezinSpacing.spacing40;

  final KezinProfileView view;

  /// Figma `Name`.
  final String name;

  /// Figma `Meta`: city, time on Kezin, languages; null hides it.
  final String? meta;

  /// Figma `Show Commercial`: the Commercial badge text; null hides it.
  final String? commercialLabel;

  final ImageProvider? avatar;

  /// Figma `Cover Image`; null is `Cover=Default`.
  final ImageProvider? cover;

  /// Figma `Cover Alt` (BRQ-02 R12).
  final String? coverAlt;

  /// Own view only.
  final KezinProfileUpload upload;

  /// 0–1; null is indeterminate.
  final double? uploadProgress;

  /// For example «Добавить обложку» / «Изменить обложку» (own view).
  final String? coverActionLabel;

  /// Opens the cover actions (own view): the cover and its button.
  final VoidCallback? onCoverTap;

  /// Own view: opens the avatar actions. Other view: opens the photo full
  /// screen (BRQ-02 S9.6, AC19); null keeps the avatar inert.
  final VoidCallback? onAvatarTap;

  /// For example «Редактировать» (own view).
  final String? editLabel;
  final VoidCallback? onEdit;

  /// Settings icon button (own view); null hides it.
  final VoidCallback? onSettings;

  /// Back icon button (other view); null hides it.
  final VoidCallback? onBack;

  /// More icon button (other view); null hides it.
  final VoidCallback? onMore;

  /// The page is reloading: the identity column makes room for the spinner
  /// under the cover and avatar.
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final own = view == KezinProfileView.own;
    final upload = own ? this.upload : KezinProfileUpload.none;
    final meta = this.meta;
    final commercialLabel = this.commercialLabel?.isEmpty ?? true
        ? null
        : this.commercialLabel;
    return KezinProductFallbackWidth(
      width: KezinSize.referenceWidthMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing12,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final coverHeight =
                  constraints.maxWidth / KezinSize.profileCoverAspect;
              final overlap = coverHeight * KezinSize.profileAvatarOverlapShare;
              return KezinOverscrollPin(
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: coverHeight,
                          child: _Cover(
                            cover: cover,
                            coverAlt: coverAlt,
                            uploading: upload == KezinProfileUpload.cover,
                            progress: uploadProgress,
                            onTap: own && upload != KezinProfileUpload.cover
                                ? onCoverTap
                                : null,
                          ),
                        ),
                        SizedBox(height: KezinSize.profileAvatarRing - overlap),
                      ],
                    ),
                    PositionedDirectional(
                      // Below the status bar and the camera cut-out.
                      top:
                          MediaQuery.paddingOf(context).top +
                          KezinSpacing.spacing12,
                      start: KezinSpacing.spacing16,
                      end: KezinSpacing.spacing16,
                      child: _TopActions(
                        own: own,
                        onPhoto: cover != null,
                        coverActionLabel: coverActionLabel,
                        onCoverAction: upload == KezinProfileUpload.cover
                            ? null
                            : onCoverTap,
                        onSettings: onSettings,
                        onBack: onBack,
                        onMore: onMore,
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 0,
                      start: KezinSpacing.spacing16,
                      end: KezinSpacing.spacing16,
                      child: _AvatarRow(
                        name: name,
                        avatar: avatar,
                        own: own,
                        uploading: upload == KezinProfileUpload.avatar,
                        progress: uploadProgress,
                        onAvatarTap: upload != KezinProfileUpload.avatar
                            ? onAvatarTap
                            : null,
                        editLabel: own ? editLabel : null,
                        onEdit: onEdit,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          AnimatedPadding(
            duration: KezinMotion.durationMedium,
            curve: KezinMotion.easingStandard,
            padding: EdgeInsetsDirectional.only(
              start: KezinSpacing.spacing16,
              end: KezinSpacing.spacing16,
              top: refreshing ? refreshGap : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing4,
              children: [
                Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: text.headlineMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (commercialLabel != null)
                      KezinStatusLabel(label: commercialLabel),
                  ],
                ),
                if (meta != null)
                  Text(
                    meta,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The cover: photo or mountain art, the upload scrim and progress, and in
/// the own view a button opening the cover actions.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.cover,
    required this.coverAlt,
    required this.uploading,
    required this.progress,
    required this.onTap,
  });

  final ImageProvider? cover;
  final String? coverAlt;
  final bool uploading;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final cover = this.cover;
    final coverAlt = this.coverAlt;
    final onTap = this.onTap;
    final hasAlt = coverAlt != null && coverAlt.isNotEmpty;
    final art = cover == null
        ? const KezinCoverArt()
        : ColoredBox(
            color: scheme.surfaceContainerHigh,
            child: Image(
              image: cover,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: hasAlt ? coverAlt : null,
              excludeFromSemantics: !hasAlt,
              // The art stands in for the photo, so it keeps the alt text.
              errorBuilder: (context, error, stackTrace) => Semantics(
                image: hasAlt,
                label: hasAlt ? coverAlt : null,
                excludeSemantics: !hasAlt,
                child: const KezinCoverArt(),
              ),
            ),
          );
    final layers = Stack(
      fit: StackFit.expand,
      children: [
        art,
        if (uploading) ...[
          ColoredBox(
            color: scheme.scrim.withValues(alpha: KezinState.overlayScrim),
          ),
          // Along the bottom, past the avatar ring that covers its start.
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start:
                    KezinSpacing.spacing16 +
                    KezinSize.profileAvatarRing +
                    KezinSpacing.spacing8,
                end: KezinSpacing.spacing16,
                bottom: KezinSpacing.spacing8,
              ),
              child: KezinProgress(
                value: progress,
                semanticLabel: context.l10n.profileUploading,
              ),
            ),
          ),
        ],
      ],
    );
    if (onTap == null) return layers;
    // Pointers only: the cover-action button is the one focusable,
    // announced control for the same action.
    return ExcludeFocus(
      child: ExcludeSemantics(
        child: KezinPressable(
          onPressed: onTap,
          shape: KezinShape.shapeNone,
          padding: EdgeInsets.zero,
          child: SizedBox.expand(child: layers),
        ),
      ),
    );
  }
}

/// The actions on the cover: Back · More (other view) or the cover action
/// and Settings (own view).
class _TopActions extends StatelessWidget {
  const _TopActions({
    required this.own,
    required this.onPhoto,
    required this.coverActionLabel,
    required this.onCoverAction,
    required this.onSettings,
    required this.onBack,
    required this.onMore,
  });

  final bool own;
  final bool onPhoto;
  final String? coverActionLabel;
  final VoidCallback? onCoverAction;
  final VoidCallback? onSettings;
  final VoidCallback? onBack;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final type = onPhoto ? KezinButtonType.secondary : KezinButtonType.text;
    final coverActionLabel = this.coverActionLabel;
    final onSettings = this.onSettings;
    final onBack = this.onBack;
    final onMore = this.onMore;
    return Row(
      spacing: KezinSpacing.spacing8,
      children: [
        if (!own && onBack != null)
          KezinIconButton(
            icon: KezinIcons.arrowBack,
            semanticLabel: context.l10n.profileBack,
            type: type,
            onPressed: onBack,
          ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: own && coverActionLabel != null
                ? KezinButton(
                    label: coverActionLabel,
                    type: KezinButtonType.secondary,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: onCoverAction,
                  )
                : null,
          ),
        ),
        if (own && onSettings != null)
          KezinIconButton(
            icon: KezinIcons.settings,
            semanticLabel: context.l10n.profileSettings,
            type: type,
            onPressed: onSettings,
          ),
        if (!own && onMore != null)
          KezinIconButton(
            icon: KezinIcons.moreVert,
            semanticLabel: context.l10n.profileMore,
            type: type,
            onPressed: onMore,
          ),
      ],
    );
  }
}

/// The avatar in its `Surface` ring (with the camera badge in the own
/// view) and the Edit button at the bottom end.
class _AvatarRow extends StatelessWidget {
  const _AvatarRow({
    required this.name,
    required this.avatar,
    required this.own,
    required this.uploading,
    required this.progress,
    required this.onAvatarTap,
    required this.editLabel,
    required this.onEdit,
  });

  final String name;
  final ImageProvider? avatar;
  final bool own;
  final bool uploading;
  final double? progress;
  final VoidCallback? onAvatarTap;
  final String? editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final editLabel = this.editLabel;
    final onAvatarTap = this.onAvatarTap;
    final ring = SizedBox.square(
      dimension: KezinSize.profileAvatarRing,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surface,
          shape: const CircleBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing4),
          child: KezinAvatar(
            size: KezinAvatarSize.extraLarge,
            image: avatar,
            name: name,
            loading: uploading,
            progress: uploading ? progress : null,
          ),
        ),
      ),
    );
    // The badge sits outside the pressable: its circular shape would clip
    // the badge's corner, which lies beyond the ring.
    final avatarButton = onAvatarTap == null
        ? ring
        : KezinPressable(
            onPressed: onAvatarTap,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
            semanticHint: own
                ? context.l10n.profileChangeAvatar
                : context.l10n.profileViewAvatar,
            child: ring,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: KezinSpacing.spacing8,
      children: [
        Stack(
          children: [
            avatarButton,
            if (own && !uploading)
              const PositionedDirectional(
                end: 0,
                bottom: 0,
                child: IgnorePointer(child: _CameraBadge()),
              ),
          ],
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: editLabel != null
                ? KezinButton(
                    label: editLabel,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: onEdit,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// 28 `Primary` circle with a 2 dp `Surface` stroke and the 16 `Camera`
/// glyph in `On Primary`. Decorative: the avatar is the button.
class _CameraBadge extends StatelessWidget {
  const _CameraBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return SizedBox.square(
      dimension: KezinSize.profileCameraBadge,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.primary,
          shape: CircleBorder(
            side: BorderSide(
              color: scheme.surface,
              width: KezinSize.strokeEmphasized,
            ),
          ),
        ),
        child: Center(
          child: KezinIcon(
            KezinIcons.camera,
            size: KezinSize.iconSmall,
            color: scheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
