import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The "Log out" row of the Profile tab with its confirmation Dialog
/// (irreversible actions ask first). It replaces the log-out button of the
/// old template edit screen, which the profile editor (Story 102.3) does
/// not carry. Needs a `CoreNavigationBloc` above it.
class ProfileSignOutGroup extends StatelessWidget {
  const ProfileSignOutGroup({super.key});

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final accepted = await KezinAlert.show<bool>(
      context,
      title: l10n.profileEditLogoutDialogTitle,
      description: l10n.profileEditLogoutDialogMessage,
      tone: KezinOverlayTone.warning,
      primaryAction: KezinOverlayAction(
        label: l10n.profileEditLogout,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(label: l10n.dismiss, value: false),
    );
    if ((accepted ?? false) && context.mounted) {
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.loggedOut(),
      );
    }
  }

  @override
  Widget build(BuildContext context) => KezinListGroup(
    rounded: true,
    children: [
      KezinSettingsRow(
        title: context.l10n.profileEditLogout,
        accessory: KezinSettingsAccessory.none,
        tone: KezinActionTone.destructive,
        onTap: () => unawaited(_confirm(context)),
      ),
    ],
  );
}
