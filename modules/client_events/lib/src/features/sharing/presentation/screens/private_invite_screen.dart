import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_invite/private_invite_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_invite_view.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A private link opened by `/i/{token}` (BRQ-07 S5, R6, AC10, AC11): the
/// restricted view of the Private Event and "Join". A guest signs in or
/// registers first and returns through the pending action
/// `join_private_link`; a signed-in person opens the link and lands on the
/// event page, where the one-tap Join confirms (nothing is joined without it).
@RoutePage()
class PrivateInviteScreen extends StatelessWidget implements AutoRouteWrapper {
  const PrivateInviteScreen({@PathParam() required this.token, super.key});

  final String token;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<PrivateInviteBloc>(param1: token)
          ..add(const PrivateInviteEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<PrivateInviteBloc, PrivateInviteState>(
        listenWhen: (previous, current) =>
            previous.openEventId != current.openEventId,
        listener: (context, state) {
          final eventId = state.openEventId;
          if (eventId == null) return;
          // The invite page makes way for the event page.
          final router = context.router;
          unawaited(router.maybePop());
          unawaited(router.pushPath(ClientEventsPaths.eventPageOf(eventId)));
        },
      ),
      BlocListener<PrivateInviteBloc, PrivateInviteState>(
        listenWhen: (previous, current) =>
            previous.joinFailureSerial != current.joinFailureSerial,
        listener: (context, state) {
          final failure = state.joinFailure;
          if (failure == null) return;
          KezinSnackbar.show(
            context,
            message: failure.invitationMessage(context),
          );
        },
      ),
    ],
    child: Scaffold(
      appBar: KezinAppBar(
        title: context.l10n.privateInviteTitle,
        onBack: () => unawaited(context.router.maybePop()),
      ),
      body: PrivateInviteView(
        onJoin: () => context.read<CurrentUserReader>().userId == null
            ? _signInFor(context)
            : _join(context),
        onBack: () => unawaited(context.router.maybePop()),
      ),
    ),
  );

  void _join(BuildContext context) => context.read<PrivateInviteBloc>().add(
    const PrivateInviteEvent.joinPressed(),
  );

  /// A guest taps Join: the sign-in flow opens with the pending action
  /// `join_private_link` (S5 step 2, AC11). The flow stacks under the pages
  /// above the shell, so this page closes.
  void _signInFor(BuildContext context) {
    final router = context.router;
    unawaited(
      context.startSignIn(
        intent: PendingAction(
          type: PendingAction.joinPrivateLinkType,
          token: token,
        ),
      ),
    );
    unawaited(router.maybePop());
  }
}
