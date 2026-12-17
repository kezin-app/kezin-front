import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// The question asked before unsaved input is left (BRQ-13 R16). Keeping the
/// form is the outlined action and what Escape and the scrim do.
abstract final class AdminLeavePrompt {
  static Future<bool> ask(BuildContext context, AdminLeaveKind kind) async {
    final l10n = context.l10n;
    final discard = kind == AdminLeaveKind.discard;
    final go = await DsAlert.show<bool>(
      context,
      title: discard ? l10n.unsavedDiscardTitle : l10n.unsavedSwitchTitle,
      description: discard
          ? l10n.unsavedDiscardMessage
          : l10n.unsavedSwitchMessage,
      tone: discard ? DsOverlayTone.error : DsOverlayTone.warning,
      primaryAction: DsOverlayAction(
        label: discard ? l10n.unsavedDiscard : l10n.unsavedSwitch,
        value: true,
        destructive: discard,
      ),
      secondaryAction: DsOverlayAction(
        label: l10n.unsavedKeepEditing,
        value: false,
      ),
    );
    return go ?? false;
  }
}
