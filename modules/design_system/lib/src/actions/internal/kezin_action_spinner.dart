import 'package:design_system/src/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// `.Shared/Internal/Spinner`: the loading indicator of actions, in the
/// label color it is given.
class KezinActionSpinner extends StatelessWidget {
  const KezinActionSpinner({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: KezinSize.progressCircular,
    child: CircularProgressIndicator(
      color: color,
      // Figma draws the arc only; a clear track hides the theme's
      // `circularTrackColor`.
      backgroundColor: color.withValues(alpha: 0),
      strokeWidth: KezinSize.progressCircularStroke,
    ),
  );
}
