import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/guest_tab_wall.dart';
import 'package:client_app/src/common/presentation/widgets/main_tab_placeholder.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The My events tab (BRQ-01 R18): a registration wall for a guest (R17,
/// S11, AC21; Figma context `MyEvents`), otherwise the lists of the plans
/// module (Epic 107).
@RoutePage()
class MyEventsTabScreen extends StatelessWidget {
  const MyEventsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userId = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.id,
    );
    final guest = userId == null;
    return MainTabTickerMode(
      child: guest
          ? GuestTabWall(
              tab: ClientMainTab.myEvents,
              title: l10n.myEventsWallTitle,
              description: l10n.myEventsWallDescription,
              benefits: [
                l10n.myEventsWallBenefitSignUps,
                l10n.myEventsWallBenefitChats,
                l10n.myEventsWallBenefitReminders,
              ],
            )
          : MyEventsView(
              ownerId: userId ?? '',
              onFindEvent: () =>
                  context.tabsRouter.setActiveIndex(ClientMainTab.feed.index),
            ),
    );
  }
}
