import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Result feedback` of `Shared/SearchQuickResults`
/// (`Content=Empty` and `Content=Error`): padding 16, gap 12; a 24 dp icon,
/// a `title/medium` title and a `body/medium` description in
/// `On Surface Variant`, both wrapping, and an optional full-width text
/// button. Announced as a live region when it appears.
class KezinSearchFeedback extends StatelessWidget {
  const KezinSearchFeedback({
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final KezinIcons icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final text = context.kezinText;
    final description = this.description;
    final actionLabel = this.actionLabel;

    return Padding(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing12,
              children: [
                KezinIcon(icon, color: colors.onSurface),
                Text(
                  title,
                  style: text.titleMedium?.copyWith(color: colors.onSurface),
                ),
                if (description != null)
                  Text(
                    description,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (actionLabel != null)
            KezinButton(
              label: actionLabel,
              type: KezinButtonType.text,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
