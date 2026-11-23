import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_tone.dart';
import 'package:design_system/src/desktop/overlays/kezin_dialog.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/mobile/overlays/kezin_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The adaptive Alert of Global Rules: a confirmation or a result that
/// needs a decision. Below 840 dp window width it opens a
/// `Mobile/BottomSheet` `Type=Alert`, from 840 a `Desktop/Dialog`
/// `Type=Alert`; both show the same title, description, tone and actions
/// and complete with the value of the action that closed them (null when
/// dismissed). Irreversible actions pass a destructive `primaryAction`.
/// Both open on the root navigator by default, so the scrim covers the
/// app's navigation bar.
abstract final class KezinAlert {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required KezinOverlayAction<T> primaryAction,
    String? description,
    KezinOverlayAction<T>? secondaryAction,
    KezinOverlayTone tone = KezinOverlayTone.info,
    bool showIcon = true,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    if (MediaQuery.sizeOf(context).width < KezinSize.breakpointExpanded) {
      return KezinBottomSheet.show<T>(
        context,
        dismissible: dismissible,
        useRootNavigator: useRootNavigator,
        builder: (context) => KezinBottomSheet<T>(
          type: KezinBottomSheetType.alert,
          title: title,
          content: description,
          tone: tone,
          showIcon: showIcon,
          primaryAction: primaryAction,
          secondaryAction: secondaryAction,
        ),
      );
    }
    return KezinDialog.show<T>(
      context,
      dismissible: dismissible,
      useRootNavigator: useRootNavigator,
      maxWidth: KezinSize.dialogAlertMaxWidth,
      builder: (context) => KezinDialog<T>(
        type: KezinDialogType.alert,
        title: title,
        description: description,
        tone: tone,
        showIcon: showIcon,
        primaryAction: primaryAction,
        secondaryAction: secondaryAction,
      ),
    );
  }
}
