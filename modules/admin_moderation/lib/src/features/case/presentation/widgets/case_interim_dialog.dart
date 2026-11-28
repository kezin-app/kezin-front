import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The dialog that opens at once after a case is triaged S1 (BRQ-13 S1
/// step 4): an S1 case needs its interim measure (hide content or suspend
/// pending review) now. It cannot be dismissed with the scrim or Escape;
/// the only ways out are "Apply interim measure", which opens the action
/// dialog, and the explicit "Apply later", which keeps the case flagged
/// (`CaseInterimBanner`).
abstract final class CaseInterimDialog {
  /// Completes with true when the moderator chose to apply the measure now.
  static Future<bool> show(BuildContext context) async {
    final apply = await KezinDialog.show<bool>(
      context,
      dismissible: false,
      builder: (context) {
        final l10n = context.l10n;
        return KezinDialog<bool>(
          title: l10n.caseInterimDialogTitle,
          description: l10n.caseInterimDialogDescription,
          showClose: false,
          primaryAction: KezinOverlayAction<bool>(
            label: l10n.caseInterimDialogApply,
            value: true,
          ),
          secondaryAction: KezinOverlayAction<bool>(
            label: l10n.caseInterimDialogLater,
            value: false,
          ),
        );
      },
    );
    return apply ?? false;
  }
}

/// The interim measure of an S1 case (BRQ-13 S1 step 4): the interim
/// dialog, and from it the action dialog with `is_interim`. Cancelling the
/// action dialog returns to the interim dialog, so the measure is skipped
/// only with the explicit "Apply later".
abstract final class CaseInterimFlow {
  static Future<void> run(BuildContext context) async {
    while (true) {
      if (!context.mounted) return;
      final apply = await CaseInterimDialog.show(context);
      if (!apply || !context.mounted) return;
      // The case as it is now: it may have been reloaded meanwhile.
      final detail = context.read<CaseBloc>().state.opened?.detail;
      if (detail == null) return;
      final applied = await CaseActionDialog.show(
        context,
        detail: detail,
        interim: true,
      );
      if (applied) return;
    }
  }
}
