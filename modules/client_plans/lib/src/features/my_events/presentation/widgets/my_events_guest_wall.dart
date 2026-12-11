import 'package:client_plans/gen/l10n/client_plans_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees on the My events tab (BRQ-01 R17, R18, S11, AC21; Figma
/// context `MyEvents`): the guest wall with this tab's copy and no data of the
/// tab. Signing in or registering resumes the tab.
class MyEventsGuestWall extends StatelessWidget {
  const MyEventsGuestWall({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ClientPlansLocalizations.of(context);
    return GuestWall(
      title: l10n.myEventsWallTitle,
      description: l10n.myEventsWallDescription,
      benefits: [
        (icon: KezinIcons.plansOutline, label: l10n.myEventsWallBenefitSignUps),
        (icon: KezinIcons.chatsOutline, label: l10n.myEventsWallBenefitChats),
        (icon: KezinIcons.bell, label: l10n.myEventsWallBenefitReminders),
      ],
      destination: const PendingDestination.tab(ClientMainTab.myEvents),
    );
  }
}
