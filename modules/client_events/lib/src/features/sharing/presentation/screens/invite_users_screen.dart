import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/invite_users/invite_users_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/invite_users_view.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Invite" of an event (BRQ-07 S4, R5, R8, A5-A7, AC7-AC9, AC16): search
/// Kezin users by display name, tick them and send in-app invitations.
/// Opened by path.
@RoutePage()
class InviteUsersScreen extends StatelessWidget implements AutoRouteWrapper {
  const InviteUsersScreen({@PathParam() required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<InviteUsersBloc>(param1: eventId)
          ..add(const InviteUsersEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<InviteUsersBloc, InviteUsersState>(
        listenWhen: (previous, current) =>
            previous.sentSerial != current.sentSerial,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: context.l10n.inviteSent,
          tone: KezinSnackbarTone.success,
        ),
      ),
      BlocListener<InviteUsersBloc, InviteUsersState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: (context, state) {
          final failure = state.failure;
          if (failure == null) return;
          KezinSnackbar.show(
            context,
            message: failure.invitationMessage(context),
          );
        },
      ),
      BlocListener<InviteUsersBloc, InviteUsersState>(
        listenWhen: (previous, current) =>
            previous.limitSerial != current.limitSerial,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: context.l10n.inviteLimitReached(
            state.quota?.dailyLimit ?? 0,
          ),
        ),
      ),
    ],
    child: Scaffold(
      appBar: KezinAppBar(
        title: context.l10n.inviteTitle,
        onBack: () => unawaited(context.router.maybePop()),
      ),
      body: InviteUsersView(
        onAppeal: (decisionId) => unawaited(
          context.router.pushPath(
            ClientSafetyPaths.appealOf(
              decisionId,
              subject: AppealSubject.automatedDecision.name,
            ),
          ),
        ),
      ),
    ),
  );
}
