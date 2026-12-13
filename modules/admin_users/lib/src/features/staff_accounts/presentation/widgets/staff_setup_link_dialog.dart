import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the one-time setup link of a staff account (BRQ-13 4.3, D-10, 72
/// hours) once, with a copy action. It is never stored and never shown again:
/// closing the dialog drops it. The link is the secret the new member sets a
/// password with, so the dialog says to hand it over privately.
abstract final class StaffSetupLinkDialog {
  static Future<void> show(
    BuildContext context, {
    required StaffSetupLink link,
    required String memberName,
  }) => KezinDialog.show<void>(
    context,
    dismissible: false,
    builder: (_) => StaffSetupLinkDialogContent(
      link: link,
      memberName: memberName,
    ),
  );
}

class StaffSetupLinkDialogContent extends StatelessWidget {
  const StaffSetupLinkDialogContent({
    required this.link,
    required this.memberName,
    super.key,
  });

  final StaffSetupLink link;
  final String memberName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expires = AdminUsersFormatter(
      l10n,
    ).dateTime(link.expiresAt);
    return KezinDialog<void>(
      title: l10n.staffLinkTitle,
      description: l10n.staffLinkDescription(memberName, expires),
      primaryAction: KezinOverlayAction<void>(
        label: l10n.staffLinkCopy,
        closes: false,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: link.url));
          if (context.mounted) {
            KezinSnackbar.show(context, message: l10n.staffLinkCopied);
          }
        },
      ),
      secondaryAction: KezinOverlayAction<void>(label: l10n.staffLinkDone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          // The link is the node's value: a selectable text alone leaves the
          // field empty for assistive technology.
          Semantics(
            container: true,
            label: l10n.staffLinkSemantics,
            value: link.url,
            child: ExcludeSemantics(
              child: SelectableText(
                link.url,
                style: context.kezinText.bodyMedium,
              ),
            ),
          ),
          KezinBanner(
            tone: KezinBannerTone.warning,
            title: l10n.staffLinkOnceTitle,
            message: l10n.staffLinkOnceMessage,
          ),
        ],
      ),
    );
  }
}
