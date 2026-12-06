import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// "{name} invited you" with "Decline" and "Report" above the action area of
/// the event page (BRQ-07 S4 steps 2-4). Needs a [ReceivedInvitationBloc]
/// above it. It reads the invitation once a signed-in viewer's page has
/// loaded; Join stays the page's own button. A report shows its case number.
class EventInvitationNotice extends StatelessWidget {
  const EventInvitationNotice({required this.event, super.key});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ReceivedInvitationBloc, ReceivedInvitationState>(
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
      BlocListener<ReceivedInvitationBloc, ReceivedInvitationState>(
        listenWhen: (previous, current) =>
            previous.reportSerial != current.reportSerial,
        listener: (context, state) {
          final reported = state.reportedInvitation;
          final router = context.router;
          KezinSnackbar.show(
            context,
            message: context.l10n.invitationReported(state.caseNumber ?? ''),
            tone: KezinSnackbarTone.success,
            actionLabel: reported == null
                ? null
                : context.l10n.invitationBlockSender,
            onAction: reported == null
                ? null
                : () => unawaited(
                    router.pushPath(
                      ClientSafetyPaths.blockOf(
                        userId: reported.senderId,
                        name: reported.senderName,
                      ),
                    ),
                  ),
          );
        },
      ),
    ],
    child: BlocBuilder<ReceivedInvitationBloc, ReceivedInvitationState>(
      builder: (context, state) {
        final invitation = state.invitation;
        if (invitation == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final bloc = context.read<ReceivedInvitationBloc>();
        return DecoratedBox(
          decoration: BoxDecoration(color: context.kezinColors.surface),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              KezinSpacing.spacing16,
              KezinSpacing.spacing12,
              KezinSpacing.spacing16,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                Text(
                  l10n.invitationFrom(invitation.senderName),
                  style: context.kezinTextEmphasized.titleMedium.copyWith(
                    color: context.kezinColors.onSurface,
                  ),
                ),
                Row(
                  spacing: KezinSpacing.spacing8,
                  children: [
                    Expanded(
                      child: KezinButton(
                        label: l10n.invitationDecline,
                        type: KezinButtonType.outlined,
                        size: KezinButtonSize.small,
                        loading:
                            state.running == ReceivedInvitationAction.decline,
                        onPressed: () => bloc.add(
                          const ReceivedInvitationEvent.declinePressed(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: KezinButton(
                        label: l10n.invitationReport,
                        type: KezinButtonType.text,
                        tone: KezinActionTone.destructive,
                        size: KezinButtonSize.small,
                        loading:
                            state.running == ReceivedInvitationAction.report,
                        onPressed: () => bloc.add(
                          const ReceivedInvitationEvent.reportPressed(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
