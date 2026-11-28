import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/guest_tab_wall.dart';
import 'package:client_app/src/common/presentation/widgets/main_tab_placeholder.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Notifications tab (BRQ-01 R18): a registration wall for
/// a guest (BRQ-01 R17, S11, AC21; Figma context `Notifications`),
/// otherwise an empty placeholder until the notifications module arrives
/// (Epic 110).
@RoutePage()
class NotificationsTabScreen extends StatelessWidget {
  const NotificationsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guest = context.select<UserBloc, bool>(
      (bloc) => bloc.state.user == null,
    );
    return MainTabTickerMode(
      child: guest
          ? GuestTabWall(
              tab: ClientMainTab.notifications,
              title: l10n.notificationsWallTitle,
              description: l10n.notificationsWallDescription,
              benefits: [
                l10n.notificationsWallBenefitChanges,
                l10n.notificationsWallBenefitReplies,
                l10n.notificationsWallBenefitInvitations,
              ],
            )
          : MainTabPlaceholder(
              title: l10n.notificationsPlaceholderTitle,
              description: l10n.notificationsPlaceholderDescription,
            ),
    );
  }
}
