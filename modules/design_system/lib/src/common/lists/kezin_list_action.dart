import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/lists/internal/kezin_list_group_scope.dart';
import 'package:design_system/src/common/lists/internal/kezin_list_row_frame.dart';
import 'package:design_system/src/common/lists/internal/kezin_settings_row_content.dart';
import 'package:design_system/src/common/lists/kezin_grouped_row.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListAction`: an immediate action in a `KezinListGroup`, not a
/// navigation destination, for example "Change photo" or "Sign out of all
/// devices".
///
/// The settings row with no accessory: an optional plain [icon] and the
/// [title] (up to two lines, then an ellipsis) in `Primary`, or in `Error`
/// for [KezinActionTone.destructive]. The whole row calls [onPressed];
/// null is `Availability=Disabled`.
class KezinListAction extends StatelessWidget implements KezinGroupedRow {
  const KezinListAction({
    required this.title,
    required this.onPressed,
    this.icon,
    this.tone = KezinActionTone.normal,
    super.key,
  }) : assert(title != '', 'A list action needs a title');

  /// Figma `Title` of the nested row.
  final String title;

  /// Figma `Leading Icon` of the nested row.
  final KezinIcons? icon;

  /// Figma `Tone`: Primary or Destructive.
  final KezinActionTone tone;

  final VoidCallback? onPressed;

  /// The title wraps to at most this many lines.
  static const int titleMaxLines = 2;

  @override
  bool get hasLeading => icon != null;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final color = tone == KezinActionTone.destructive
        ? scheme.error
        : scheme.primary;
    final onPressed = this.onPressed;
    return KezinListRowFrame(
      shape: RoundedRectangleBorder(
        borderRadius: KezinListGroupScope.radiusOf(context),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing8,
      ),
      minHeight: KezinSize.listItem56,
      stateLayer: color,
      focusRing: scheme.primary,
      // A disabled action keeps its button semantics.
      onTap: onPressed ?? () {},
      enabled: onPressed != null,
      child: KezinSettingsRowContent(
        title: title,
        titleColor: color,
        titleMaxLines: titleMaxLines,
        leadingIcon: icon,
        leadingColor: color,
      ),
    );
  }
}
