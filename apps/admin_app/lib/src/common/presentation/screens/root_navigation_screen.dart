import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_app/src/common/presentation/widgets/auth_preferences_toggles.dart';
import 'package:admin_profile/admin_profile.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<UserBloc, UserState>(
    listenWhen: (previous, current) =>
        !previous.accessDenied && current.accessDenied,
    listener: (context, state) {
      if (state.accessDenied) {
        KezinSnackbar.show(
          context,
          message: context.l10n.adminAccessRequired,
          tone: KezinSnackbarTone.error,
        );
        context.read<UserBloc>().add(
          const UserEvent.accessDeniedAcknowledged(),
        );
      }
    },
    builder: (context, state) => Stack(
      children: [
        Positioned.fill(
          child: AutoRouter.declarative(
            routes: (_) => [adminRouteForUserState(state)],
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
        if (state.status.isSuccess && state.user == null)
          const Positioned(
            top: KezinSpacing.spacing24,
            right: KezinSpacing.spacing24,
            child: AuthPreferencesToggles(),
          ),
      ],
    ),
  );
}
