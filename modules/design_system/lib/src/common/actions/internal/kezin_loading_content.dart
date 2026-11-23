import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:material_ui/material_ui.dart';

/// The content of an action kept in layout but hidden, with the spinner
/// drawn over it, so the action keeps its size while loading.
class KezinLoadingContent extends StatelessWidget {
  const KezinLoadingContent({
    required this.color,
    required this.child,
    super.key,
  });

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Visibility.maintain(visible: false, child: child),
      KezinActionSpinner(color: color),
    ],
  );
}
