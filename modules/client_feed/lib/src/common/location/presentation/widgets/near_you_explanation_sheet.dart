import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// The in-app explanation before the system dialog (consent C2, BRQ-03 S6
/// step 1, BRQ-01 S7): approximate location, used on the device only and
/// not stored. Completes with true for "Allow", false or null otherwise.
abstract final class NearYouExplanationSheet {
  static Future<bool?> show(BuildContext context) =>
      KezinBottomSheet.show<bool>(
        context,
        useRootNavigator: true,
        builder: (sheetContext) {
          final l10n = sheetContext.l10n;
          return KezinBottomSheet<bool>(
            title: l10n.nearYouExplanationTitle,
            content: l10n.nearYouExplanationBody,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.nearYouExplanationAllow,
              value: true,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.nearYouExplanationNotNow,
              value: false,
            ),
          );
        },
      );
}
