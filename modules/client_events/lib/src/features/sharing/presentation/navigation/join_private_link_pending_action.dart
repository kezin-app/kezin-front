import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_token_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/redeem_private_link_use_case.dart';
import 'package:shared/shared.dart';

/// The `join_private_link` pending action (BRQ-07 S5 step 2, AC11; BRQ-01
/// S2): a guest tapped Join on a private link, signed in or registered and
/// confirmed "Continue with joining this event?". The link is opened and the
/// event page follows, where Join is one tap and nothing is joined without
/// it. A link that no longer works, or a cancelled event, opens the private
/// link page, which says so. A registration that was refused (under 18) never
/// reaches this handler: the pending intent is dropped (A8).
PendingActionHandler joinPrivateLinkPendingAction() => PendingActionHandler(
  label: (context) => context.l10n.pendingJoinPrivateLabel,
  run: (context, action) async {
    final token = action.token;
    if (token == null) return;
    final result = await context.di<RedeemPrivateLinkUseCase>()(
      PrivateLinkTokenParams(token),
    );
    if (!context.mounted) return;
    final outcome = result.fold<Object>((failure) => failure, (value) => value);
    switch (outcome) {
      case PrivateLinkAccepted(:final eventId):
        unawaited(
          context.router.pushPath(ClientEventsPaths.eventPageOf(eventId)),
        );
      case PrivateLinkRedemptionCancelled():
        unawaited(
          context.router.pushPath(ClientEventsPaths.privateInviteOf(token)),
        );
      case InvitationFailure(:final reason)
          when reason == InvitationFailureReason.linkInvalid ||
              reason == InvitationFailureReason.eventUnavailable:
        unawaited(
          context.router.pushPath(ClientEventsPaths.privateInviteOf(token)),
        );
      default:
        throw StateError(
          'The pending private link failed: ${outcome.runtimeType}',
        );
    }
  },
);
