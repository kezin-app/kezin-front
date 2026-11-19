import 'package:design_system/src/actions/kezin_button.dart';
import 'package:design_system/src/actions/kezin_icon_button.dart';
import 'package:design_system/src/icons/kezin_icons.dart';
import 'package:design_system/src/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SplitButton`: a Primary main action that fills the row, a 4 dp
/// gap and a round Primary menu button.
///
/// It only reports taps: the menu itself (Figma `Menu=Open` overlay) is
/// shown by the parent from [onMenuPressed] and reflected in [menuOpen].
/// Needs a bounded width, like any fill component.
class KezinSplitButton extends StatelessWidget {
  const KezinSplitButton({
    required this.label,
    required this.menuSemanticLabel,
    required this.onPressed,
    required this.onMenuPressed,
    this.menuOpen = false,
    this.loading = false,
    super.key,
  }) : assert(
         (onPressed == null) == (onMenuPressed == null),
         'Figma has no half-disabled SplitButton: pass both callbacks or '
         'neither',
       );

  /// Label of the main action.
  final String label;

  /// Localized accessible name of the menu button.
  final String menuSemanticLabel;

  /// Main action. Null, together with [onMenuPressed], is
  /// `Availability=Disabled`.
  final VoidCallback? onPressed;

  /// Menu action; null exactly when [onPressed] is null.
  final VoidCallback? onMenuPressed;

  /// Figma `Menu`: announced as the expanded state of the menu button.
  final bool menuOpen;

  /// Figma `Async=Loading`: the main part shows the spinner and the menu
  /// part is disabled.
  final bool loading;

  @override
  Widget build(BuildContext context) => Row(
    spacing: KezinSpacing.spacing4,
    children: [
      Expanded(
        child: KezinButton(
          label: label,
          onPressed: onPressed,
          loading: loading,
        ),
      ),
      MergeSemantics(
        child: Semantics(
          expanded: menuOpen,
          child: KezinIconButton(
            // The Figma component draws Arrow Forward in every variant.
            icon: KezinIcons.arrowForward,
            semanticLabel: menuSemanticLabel,
            onPressed: loading ? null : onMenuPressed,
          ),
        ),
      ),
    ],
  );
}
