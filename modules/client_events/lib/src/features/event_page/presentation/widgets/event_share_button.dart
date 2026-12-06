import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/share_outcome.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_share/event_share_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// "Share" in the app bar of the event page (BRQ-07 S1): guests and users
/// alike. Needs an [EventPageBloc] and an [EventShareBloc] above it.
/// A Private Event without a link offers the Organizer to create one and
/// tells a member to ask the Organizer (A1).
class EventShareButton extends StatelessWidget {
  const EventShareButton({super.key});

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
    child: BlocBuilder<EventPageBloc, EventPageState>(
      builder: (context, page) {
        final event = page.event;
        if (event == null) return const SizedBox.shrink();
        return BlocBuilder<EventShareBloc, EventShareState>(
          builder: (context, share) => KezinButton(
            label: context.l10n.eventShare,
            type: KezinButtonType.text,
            size: KezinButtonSize.small,
            expand: false,
            loading: share.running,
            onPressed: () => context.read<EventShareBloc>().add(
              EventShareEvent.pressed(
                title: event.title,
                isGuest: event.viewer == null,
                languageCode: Localizations.localeOf(context).languageCode,
                categoryId: event.categoryId,
                eventType: event.eventType,
              ),
            ),
          ),
        );
      },
    ),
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
