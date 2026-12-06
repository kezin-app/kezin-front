import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/share_outcome.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_share/event_share_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The answers of "Share" in the More menu of the event page (BRQ-07 S1):
/// a failure shows a Snackbar; a Private Event without a link offers the
/// Organizer to create one and tells a member to ask the Organizer (A1).
/// Needs an [EventShareBloc] above it.
class EventShareEffects extends StatelessWidget {
  const EventShareEffects({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<EventShareBloc, EventShareState>(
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
      BlocListener<EventShareBloc, EventShareState>(
        listenWhen: (previous, current) =>
            previous.needsLinkSerial != current.needsLinkSerial,
        listener: (context, state) {
          final needsLink = state.needsLink;
          if (needsLink == null) return;
          unawaited(_offerLink(context, needsLink));
        },
      ),
    ],
    child: child,
  );

  Future<void> _offerLink(
    BuildContext context,
    ShareNeedsLink needsLink,
  ) async {
    final l10n = context.l10n;
    if (!needsLink.canManageLink) {
      KezinSnackbar.show(context, message: l10n.eventShareAskOrganizer);
      return;
    }
    final eventId = context.read<EventShareBloc>().eventId;
    final create = await KezinAlert.show<bool>(
      context,
      title: l10n.eventShareNoLinkTitle,
      description: l10n.eventShareNoLinkDescription,
      primaryAction: KezinOverlayAction<bool>(
        label: l10n.eventShareCreateLink,
        value: true,
      ),
      secondaryAction: KezinOverlayAction<bool>(
        label: l10n.privateLinkCancel,
        value: false,
      ),
    );
    if ((create ?? false) && context.mounted) {
      unawaited(
        context.router.pushPath(ClientEventsPaths.privateLinkOf(eventId)),
      );
    }
  }
}
