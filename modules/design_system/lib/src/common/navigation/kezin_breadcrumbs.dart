import 'package:design_system/src/common/actions/kezin_link.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/navigation/kezin_breadcrumb.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/Breadcrumbs`.
enum KezinBreadcrumbsLayout {
  /// Every earlier page as a link.
  full,

  /// "…", the parent page as a link, and the current page.
  collapsed,
}

/// `Shared/Breadcrumbs`: the path to the current page.
///
/// Earlier pages ([items], from the root) are `Shared/Link`s, separated by
/// a 16 `Arrow Forward` in `On Surface Variant` (pointing left in RTL),
/// gap 8; the [current] page ends the path in `body/medium` `On Surface`.
/// A path that does not fit wraps onto more lines (run spacing 4); a
/// separator always starts a part, so no line ends with one. The collapsed
/// layout keeps only the parent page behind a "…"; with one earlier page
/// or none it shows the full path. Screen readers get a group named by the
/// design-system "breadcrumbs" string with the links and the current page;
/// separators are hidden and the "…" is read as how many pages it hides
/// ("2 more"). Without a width bound it takes the Figma 560.
class KezinBreadcrumbs extends StatelessWidget {
  const KezinBreadcrumbs({
    required this.items,
    required this.current,
    this.layout = KezinBreadcrumbsLayout.full,
    super.key,
  }) : assert(current != '', 'Breadcrumbs need the current page');

  /// Earlier pages, from the root to the parent of [current].
  final List<KezinBreadcrumb> items;

  /// Figma `Current`.
  final String current;

  final KezinBreadcrumbsLayout layout;

  @override
  Widget build(BuildContext context) {
    final collapsed =
        layout == KezinBreadcrumbsLayout.collapsed && items.length > 1;
    final shown = collapsed ? [items.last] : items;
    final text = context.kezinText.bodyMedium;
    final scheme = context.kezinColors;
    return KezinFiniteWidth(
      fallback: KezinSize.breadcrumbsDefaultWidth,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: context.designL10n.breadcrumbsLabel,
        child: Wrap(
          spacing: KezinSpacing.spacing8,
          runSpacing: KezinSpacing.spacing4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Each later part carries its separator in front of it, so a
            // line never ends with a separator.
            if (collapsed)
              Semantics(
                label: context.designL10n.breadcrumbsCollapsed(
                  items.length - 1,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    '…',
                    style: text?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            for (var i = 0; i < shown.length; i++)
              _Part(
                separated: collapsed || i > 0,
                child: KezinLink(
                  label: shown[i].label,
                  onPressed: shown[i].onPressed,
                ),
              ),
            _Part(
              separated: collapsed || shown.isNotEmpty,
              child: Text(
                current,
                style: text?.copyWith(color: scheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One part of the path, after a separator unless it is the first part;
/// the pair wraps together.
class _Part extends StatelessWidget {
  const _Part({required this.separated, required this.child});

  final bool separated;
  final Widget child;

  @override
  Widget build(BuildContext context) => !separated
      ? child
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Separator(),
            const SizedBox(width: KezinSpacing.spacing8),
            Flexible(child: child),
          ],
        );
}

/// Figma `Separator`: `Arrow Forward` 16, pointing to the end.
class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.flip(
      flipX: Directionality.of(context) == TextDirection.rtl,
      child: KezinIcon(
        KezinIcons.arrowForward,
        size: KezinSize.breadcrumbSeparator,
        color: context.kezinColors.onSurfaceVariant,
      ),
    ),
  );
}
