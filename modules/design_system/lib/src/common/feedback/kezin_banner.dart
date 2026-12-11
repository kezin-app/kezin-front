import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/feedback/internal/kezin_banner_title_layout.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/theme/kezin_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Tone` of `Shared/Banner`: the icon and its colour. The
/// title, not the colour, carries the meaning.
enum KezinBannerTone {
  /// Icon `Info` in `Brand`; announced as a status.
  info(KezinIcons.info, alert: false),

  /// Icon `Warning` in `Tertiary`; announced as a status.
  warning(KezinIcons.warning, alert: false),

  /// Icon `Error` in `Error`; announced as an alert.
  error(KezinIcons.error, alert: true),

  /// Icon `Status/Success` in `Primary`; announced as a status.
  success(KezinIcons.statusSuccess, alert: false),

  /// Icon `Offline` in `On Surface Variant`; announced as an alert.
  offline(KezinIcons.offline, alert: true);

  const KezinBannerTone(this.icon, {required this.alert});

  /// The Figma default `Icon` of the tone.
  final KezinIcons icon;

  /// Whether screen readers treat the banner as an alert, not a status.
  final bool alert;
}

/// Figma property `Layout` of `Shared/Banner`.
enum KezinBannerLayout {
  /// Inside the content, Corner/Large.
  inline,

  /// Across the screen under the app bar or header, square corners.
  fullWidth,
}

/// `Shared/Banner`: a persistent message about the account or the system
/// ("No connection", "Confirm your phone") that does not block the screen
/// and never goes away by itself. Results of an action are snackbars,
/// decisions are dialogs.
///
/// A `Brand` 8 % tint (under [KezinDesktopTheme] the colour of the tone)
/// behind a 20 dp tone icon, the [title] (`body/medium`
/// `On Surface`), the optional [message] (`body/medium` `On Surface
/// Variant`) and up to two text actions (`Shared/Button/Text` Small); texts
/// wrap and are never cut. Without a message (`Content=Title`) it is one
/// row of at least 48 with the actions at the end; when the title does not
/// fit on one line beside the actions, it takes the full width and the
/// actions move under it, at the end. With a
/// message (`Content=Title + Message`) the actions sit under the text, at
/// the end.
///
/// [onClose] null is `Show Close=false`; the close button calls it and the
/// caller removes the banner. Fills the width its parent gives (360
/// where it is unbounded). Announced as a status or an alert and as a
/// live region.
class KezinBanner extends StatelessWidget {
  const KezinBanner({
    required this.title,
    this.tone = KezinBannerTone.info,
    this.layout = KezinBannerLayout.inline,
    this.message,
    this.showIcon = true,
    this.icon,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.primaryActionLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.onClose,
    super.key,
  }) : assert(title != '', 'A banner needs a title');

  /// Figma `Title`.
  final String title;
  final KezinBannerTone tone;
  final KezinBannerLayout layout;

  /// Figma `Message`; null is `Content=Title`.
  final String? message;

  /// Figma `Show Icon`.
  final bool showIcon;

  /// Figma `Icon` swap; null uses the icon of the [tone].
  final KezinIcons? icon;

  /// Figma `Primary Action`; null is `Show Actions=false`.
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// The primary action runs: its button shows the loading state (the
  /// label hides, a spinner takes its place, taps are ignored).
  final bool primaryActionLoading;

  /// Figma `Secondary Action`; null is `Show Secondary Action=false`.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  /// Figma `Show Close` and the close callback.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final message = this.message;
    final onClose = this.onClose;
    final primaryLabel = primaryActionLabel;
    final secondaryLabel = secondaryActionLabel;
    final iconColor = switch (tone) {
      KezinBannerTone.info => context.kezinBrand.brand,
      KezinBannerTone.warning => scheme.tertiary,
      KezinBannerTone.error => scheme.error,
      KezinBannerTone.success => scheme.primary,
      KezinBannerTone.offline => scheme.onSurfaceVariant,
    };

    final iconBadge = showIcon
        ? SizedBox.square(
            dimension: KezinSize.bannerIconBadge,
            child: Center(
              child: KezinIcon(
                icon ?? tone.icon,
                size: KezinSize.bannerIcon,
                color: iconColor,
              ),
            ),
          )
        : null;
    final titleText = Text(
      title,
      style: text.bodyMedium?.copyWith(color: scheme.onSurface),
    );
    final close = onClose == null
        ? null
        : KezinIconButton(
            icon: KezinIcons.close,
            semanticLabel: context.designL10n.feedbackClose,
            onPressed: onClose,
            type: KezinButtonType.text,
          );
    final actions = [
      if (primaryLabel != null)
        KezinButton(
          label: primaryLabel,
          onPressed: onPrimaryAction,
          loading: primaryActionLoading,
          type: KezinButtonType.text,
          size: KezinButtonSize.small,
          expand: false,
        ),
      if (secondaryLabel != null)
        KezinButton(
          label: secondaryLabel,
          onPressed: onSecondaryAction,
          type: KezinButtonType.text,
          size: KezinButtonSize.small,
          expand: false,
        ),
    ];
    final actionBar = actions.isEmpty
        ? null
        : OverflowBar(
            spacing: KezinSpacing.spacing8,
            overflowSpacing: KezinSpacing.spacing8,
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            children: actions,
          );

    final Widget content;
    if (message == null) {
      // Content=Title: one row; the actions move under the title when both
      // do not fit.
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: KezinSize.buttonMedium),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            KezinSpacing.spacing16,
            KezinSpacing.spacing4,
            KezinSpacing.spacing4,
            KezinSpacing.spacing4,
          ),
          child: Row(
            spacing: KezinSpacing.spacing12,
            children: [
              ?iconBadge,
              Expanded(
                child: actions.isEmpty
                    ? titleText
                    : KezinBannerTitleLayout(
                        title: titleText,
                        actions: OverflowBar(
                          spacing: KezinSpacing.spacing8,
                          overflowSpacing: KezinSpacing.spacing8,
                          overflowAlignment: OverflowBarAlignment.end,
                          children: actions,
                        ),
                        spacing: KezinSpacing.spacing12,
                        runSpacing: KezinSpacing.spacing8,
                      ),
              ),
              ?close,
            ],
          ),
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KezinSpacing.spacing16,
          KezinSpacing.spacing12,
          KezinSpacing.spacing4,
          KezinSpacing.spacing4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: KezinSpacing.spacing12,
                bottom: KezinSpacing.spacing8,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KezinSpacing.spacing12,
                children: [
                  ?iconBadge,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        titleText,
                        Text(
                          message,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?close,
                ],
              ),
            ),
            ?actionBar,
          ],
        ),
      );
    }

    final inline = layout == KezinBannerLayout.inline;
    final tint = KezinDesktopTheme.of(context)
        ? iconColor
        : context.kezinBrand.brand;
    return KezinFiniteWidth(
      fallback: KezinSize.bannerDefaultWidth,
      child: Semantics(
        container: true,
        role: tone.alert ? SemanticsRole.alert : SemanticsRole.status,
        // Android and iOS announce live regions, not roles; the role and
        // the live region must sit on separate nodes.
        child: Semantics(
          container: true,
          liveRegion: true,
          child: ClipRRect(
            borderRadius: inline
                ? KezinShape.radiusLarge
                : KezinShape.radiusNone,
            child: ColoredBox(
              color: tint.withValues(alpha: KezinState.tint),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
