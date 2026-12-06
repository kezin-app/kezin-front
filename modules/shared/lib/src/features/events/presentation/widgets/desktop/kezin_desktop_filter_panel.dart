import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_actions.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_column.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_header.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';

/// `Product/Desktop/FilterPanel`: the filter side panel of the desktop
/// layouts — the Web Admin user list with `KezinAdminUserFilterContent`
/// (Figma `Status` All / Active / Blocked is that content's selection) or
/// the feed with `KezinEventFilterContent`.
///
/// `Surface`, Corner/Large, padding 24, column gap 16: the header ([title]
/// `title/large`, optional [subtitle], Close), the [content] slot and the
/// actions under a 1 dp `Outline Variant` line, side by side in equal
/// halves (gap 12): `Button/Outlined` Medium [resetLabel] and
/// `Button/Primary` Medium [applyLabel]. A null [onReset] or [onApply]
/// disables its button; Close ([onClose]) is always there. With a height
/// bound the content scrolls between the fixed header and actions. Without
/// a width bound the panel takes the Figma 520.
class KezinDesktopFilterPanel extends StatelessWidget {
  const KezinDesktopFilterPanel({
    required this.title,
    required this.content,
    required this.resetLabel,
    required this.onReset,
    required this.applyLabel,
    required this.onApply,
    required this.onClose,
    this.subtitle,
    super.key,
  }) : assert(title != '', 'The panel needs a title'),
       assert(
         resetLabel != '' && applyLabel != '',
         'Reset and Apply need labels',
       );

  /// For example «Фильтры».
  final String title;

  /// Optional line under the title; null or empty hides it.
  final String? subtitle;
  final Widget content;
  final String resetLabel;
  final VoidCallback? onReset;
  final String applyLabel;
  final VoidCallback? onApply;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => KezinProductFallbackWidth(
    width: KezinSize.filterPanelDesktopWidth,
    child: Material(
      color: context.kezinColors.surface,
      shape: KezinShape.shapeLarge,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: KezinPanelColumn(
          gap: KezinSpacing.spacing16,
          header: [
            KezinPanelHeader(
              title: title,
              subtitle: subtitle,
              titleStyle: context.kezinText.titleLarge,
              onClose: onClose,
            ),
          ],
          body: content,
          footer: KezinPanelActions(
            secondaryLabel: resetLabel,
            onSecondary: onReset,
            primaryLabel: applyLabel,
            onPrimary: onApply,
            stacked: false,
            divided: true,
          ),
        ),
      ),
    ),
  );
}
