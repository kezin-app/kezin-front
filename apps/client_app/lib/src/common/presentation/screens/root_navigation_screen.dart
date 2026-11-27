import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/client_root_route_resolver.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The declarative root stack: the session decides the screen, and a
/// guest's sign-in request stacks the auth flow over the shell (BRQ-01
/// R18, AC21, AC22). Popping the flow, or a user appearing, clears the
/// request.
@RoutePage()
class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final signInRequest = context.read<SignInRequest>();
    return BlocListener<UserBloc, UserState>(
      listenWhen: (previous, current) =>
          previous.user == null && current.user != null,
      listener: (context, state) => signInRequest.clear(),
      child: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) => Stack(
          children: [
            Positioned.fill(
              child: ValueListenableBuilder<bool>(
                valueListenable: signInRequest.requested,
                builder: (context, signInRequested, child) =>
                    AutoRouter.declarative(
                      routes: (_) => clientRoutesForUserState(
                        state,
                        signInRequested: signInRequested,
                      ),
                      onPopRoute: (route, _) {
                        if (route.name == AuthWrapperRoute.name) {
                          _clearAfterBuild(signInRequest);
                        }
                      },
                    ),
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
                    onPrimaryAction: () => context.read<UserBloc>().add(
                      const UserEvent.refreshUser(),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  /// The navigator also reports pages the declarative list removed, while
  /// it rebuilds; the flag then changes after that frame.
  static void _clearAfterBuild(SignInRequest signInRequest) {
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) => signInRequest.clear());
    } else {
      signInRequest.clear();
    }
  }
}
