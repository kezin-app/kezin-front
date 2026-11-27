import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The root of the admin content. It starts the session check when it is
/// first built; the desktop gate builds it only once the window has been
/// wide, so a narrow window never sends the request.
@RoutePage()
class RootNavigationScreen extends StatefulWidget {
  const RootNavigationScreen({super.key});

  @override
  State<RootNavigationScreen> createState() => _RootNavigationScreenState();
}

class _RootNavigationScreenState extends State<RootNavigationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SessionBloc>().add(const SessionEvent.checkRequested());
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SessionBloc, SessionState>(
    listenWhen: (previous, current) =>
        !previous.accessDenied && current.accessDenied,
    listener: (context, state) {
      KezinSnackbar.show(
        context,
        message: context.l10n.adminAccessRequired,
        tone: KezinSnackbarTone.error,
      );
      context.read<SessionBloc>().add(
        const SessionEvent.accessDeniedAcknowledged(),
      );
    },
    builder: (context, state) => Stack(
      children: [
        Positioned.fill(
          child: AutoRouter.declarative(
            routes: (_) => [adminRouteForSessionState(state)],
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
                onPrimaryAction: () => context.read<SessionBloc>().add(
                  const SessionEvent.checkRequested(),
                ),
              ),
            ),
      ],
    ),
  );
}
