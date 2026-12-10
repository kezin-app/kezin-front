import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/client_root_route_resolver.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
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
/// R18, AC21, AC22), or the registration for an identity without an
/// account (BRQ-01 S5). Popping either, or a user appearing, clears its
/// request; a user appearing from the registration completes it, so the
/// shell opens the Feed (Story 101.3, D6).
@RoutePage()
class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final signInRequest = context.read<SignInRequest>();
    final registrationRequest = context.read<RegistrationRequest>();
    final deletionRequest = context.read<AccountDeletionRequest>();
    return BlocListener<UserBloc, UserState>(
      listenWhen: (previous, current) =>
          previous.user == null && current.user != null,
      listener: (context, state) {
        signInRequest.clear();
        // A user who signed in leaves the refused sign-in behind.
        deletionRequest.clear();
        if (registrationRequest.requested.value) {
          registrationRequest.complete();
        }
      },
      child: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) => Stack(
          children: [
            Positioned.fill(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  signInRequest.requested,
                  registrationRequest.requested,
                  signInRequest.accountEpoch,
                  signInRequest.presentedAbove,
                  registrationRequest.presentedAbove,
                  deletionRequest.notice,
                ]),
                builder: (context, child) => KeyedSubtree(
                  key: ValueKey(signInRequest.accountEpoch.value),
                  child: AutoRouter.declarative(
                    routes: (_) => clientRoutesForUserState(
                      state,
                      signInRequested: signInRequest.requested.value,
                      registrationRequested:
                          registrationRequest.requested.value,
                      deletion: deletionRequest.notice.value,
                      flowPresentedAbove:
                          signInRequest.presentedAbove.value ||
                          registrationRequest.presentedAbove.value,
                    ),
                    onPopRoute: (route, _) {
                      if (route.name == AuthWrapperRoute.name) {
                        _clearAfterBuild(signInRequest.clear);
                      } else if (route.name == RegistrationRoute.name) {
                        _clearAfterBuild(registrationRequest.clear);
                      } else if (route.name == AccountDeletionRoute.name) {
                        _clearAfterBuild(deletionRequest.clear);
                      }
                    },
                  ),
                ),
              ),
            ),
            if (state.user == null &&
                (state.status.isError || state.status.isLoading))
              Positioned.fill(child: _SessionLoadFailure(state: state)),
          ],
        ),
      ),
    );
  }

  /// The navigator also reports pages the declarative list removed, while
  /// it rebuilds; the flag then changes after that frame.
  static void _clearAfterBuild(VoidCallback clear) {
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) => clear());
    } else {
      clear();
    }
  }
}

/// The session failed to load and there is no user: the error with Retry.
/// A retry keeps the error on screen with its button loading until the
/// session loads or fails again; a first load shows nothing here (the
/// splash beneath).
class _SessionLoadFailure extends StatefulWidget {
  const _SessionLoadFailure({required this.state});

  final UserState state;

  @override
  State<_SessionLoadFailure> createState() => _SessionLoadFailureState();
}

class _SessionLoadFailureState extends State<_SessionLoadFailure> {
  /// The last failure, kept while its retry runs.
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_SessionLoadFailure oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    switch (widget.state.status) {
      case ErrorStateStatus(:final failure):
        _failure = failure;
      case LoadingStateStatus():
        break;
      case InitialStateStatus() || SuccessStateStatus():
        _failure = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final failure = _failure;
    if (failure == null) return const SizedBox.shrink();
    return KezinAnswerPage(
      status: failure is NoConnectionFailure
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      title: context.l10n.sessionLoadFailureTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: context.l10n.retry,
      primaryActionLoading: widget.state.status.isLoading,
      onPrimaryAction: () =>
          context.read<UserBloc>().add(const UserEvent.refreshUser()),
    );
  }
}
