import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/guest_tab_wall.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Notifications tab (BRQ-01 R18): a registration wall for
/// a guest (BRQ-01 R17, S11, AC21; Figma context `Notifications`),
/// otherwise the notification center (BRQ-10 S3; Story 110.1) with the push
/// explanation or denied banner (Story 110.2).
@RoutePage()
class NotificationsTabScreen extends StatelessWidget {
  const NotificationsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userId = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.id,
    );
    return MainTabTickerMode(
      child: userId == null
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
          : NotificationCenterView(
              userId: userId,
              banner: const PushPromptBanner(),
            ),
    );
  }
}
