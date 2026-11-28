import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';

/// The dialog that opens at once after a case is triaged S1 (BRQ-13 S1
/// step 4): an S1 case needs its interim measure (hide content or suspend
/// pending review) now. It cannot be dismissed with the scrim or Escape;
/// the only way out without the measure is the explicit "Apply later",
/// which keeps the case flagged (`CaseInterimBanner`).
///
/// The action dialog that applies the measure (`is_interim = true`) is
/// built in the next story; until then only "Apply later" is offered, with
/// a note saying that applying an action is not available yet.
abstract final class CaseInterimDialog {
  static Future<void> show(BuildContext context) => KezinDialog.show<void>(
    context,
    dismissible: false,
    builder: (context) {
      final l10n = context.l10n;
      return KezinDialog<void>(
        title: l10n.caseInterimDialogTitle,
        description: l10n.caseInterimDialogDescription,
        showClose: false,
        primaryAction: KezinOverlayAction<void>(
          label: l10n.caseInterimDialogLater,
        ),
        child: Text(l10n.caseInterimDialogUnavailable),
      );
    },
  );
}
