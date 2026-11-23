import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:material_ui/material_ui.dart';

/// A Medium `Shared/Button` of an overlay's `Actions`: runs the action and
/// closes the overlay route with its value when the action closes.
class KezinOverlayActionButton<T> extends StatelessWidget {
  const KezinOverlayActionButton({
    required this.action,
    required this.type,
    super.key,
  });

  final KezinOverlayAction<T> action;
  final KezinButtonType type;

  @override
  Widget build(BuildContext context) => KezinButton(
    label: action.label,
    type: type,
    tone: action.destructive
        ? KezinActionTone.destructive
        : KezinActionTone.normal,
    loading: action.loading,
    onPressed: action.enabled
        ? () {
            action.onPressed?.call();
            if (action.closes) {
              KezinOverlayRoute.close<T>(context, action.value);
            }
          }
        : null,
  );
}
