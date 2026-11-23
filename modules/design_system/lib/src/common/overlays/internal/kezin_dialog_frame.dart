import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Centres a dialog panel in the window, 24 from its edges and above the
/// keyboard, at most [maxWidth] and at least [minWidth] wide (less only
/// when the window is narrower).
class KezinDialogFrame extends StatelessWidget {
  const KezinDialogFrame({
    required this.minWidth,
    required this.maxWidth,
    required this.child,
    super.key,
  });

  final double minWidth;
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding:
        MediaQuery.viewInsetsOf(context) +
        const EdgeInsets.all(KezinSpacing.spacing24),
    child: MediaQuery.removeViewInsets(
      removeLeft: true,
      removeTop: true,
      removeRight: true,
      removeBottom: true,
      context: context,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
          child: child,
        ),
      ),
    ),
  );
}
