import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Moves the Talker dock to the other side of the screen: an arrow that
/// points where the dock goes.
class TalkerDockSwapButton extends StatelessWidget {
  const TalkerDockSwapButton({
    required this.dockedRight,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final bool dockedRight;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing8),
    child: KezinIconButton(
      icon: dockedRight ? KezinIcons.arrowBack : KezinIcons.arrowForward,
      semanticLabel: label,
      type: KezinButtonType.secondary,
      size: KezinButtonSize.small,
      onPressed: onPressed,
    ),
  );
}
