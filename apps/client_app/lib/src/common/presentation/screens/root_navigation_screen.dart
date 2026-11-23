import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/client_root_route_resolver.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<UserBloc, UserState>(
    builder: (context, state) => Stack(
      children: [
        Positioned.fill(
          child: AutoRouter.declarative(
            routes: (_) => [clientRouteForUserState(state)],
          ),
        ),
        if (state.user == null)
          if (state.status case ErrorStateStatus(:final failure))
            Positioned.fill(
              child: KezinAnswerPage(
                status: failure is NoConnectionFailure
                    ? KezinAnswerPageStatus.offline
                    : KezinAnswerPageStatus.error,
                title: context.l10n.sessionLoadFailureTitle,
                description: failure.messageTextOrDefault(context),
                primaryActionLabel: context.l10n.retry,
                onPrimaryAction: () =>
                    context.read<UserBloc>().add(const UserEvent.refreshUser()),
              ),
            ),
      ],
    ),
  );
}
