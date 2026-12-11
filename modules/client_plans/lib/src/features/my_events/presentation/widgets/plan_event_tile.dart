import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// One item of My events: the event card with its status and, under it, the
/// chat entry and the next action (BRQ-08 S1). Tapping the card opens the
/// event page, or the event form for the Draft of this device (BRQ-04 S1.3).
class PlanEventTile extends StatelessWidget {
  const PlanEventTile({required this.item, super.key});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = item.startAt;
    final wall = start?.toUtc().add(_almatyOffset);
    final coverUrl = item.coverUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinEventCard(
          title: item.title.isEmpty ? l10n.planDraftUntitled : item.title,
          dateTime: wall == null
              ? l10n.planNoDate
              : l10n.planDateTime(wall, wall),
          day: wall == null ? '–' : l10n.planDay(wall),
          month: wall == null ? '' : l10n.planMonth(wall),
          weekday: wall == null ? '' : l10n.planWeekday(wall),
          status: _cardStatus(item),
          statusLabel: _statusLabel(context, item),
          cover: resolveMediaImage(coverUrl),
          coverAlt: item.coverAlt,
          location: item.placeName,
          onTap: () => unawaited(
            context.router.pushPath(
              item.isDeviceDraft
                  ? ClientEventsPaths.createEvent()
                  : ClientEventsPaths.eventPageOf(item.eventId),
            ),
          ),
        ),
        _TileActions(item: item),
      ],
    );
  }

  static const _almatyOffset = Duration(hours: 5);
}

KezinEventCardStatus _cardStatus(PlanItem item) {
  if (item.isCancelled) return KezinEventCardStatus.cancelled;
  final checkOff = item.checkOff;
  if (item.role == PlanRole.organizer && checkOff != null) {
    return checkOff == PlanCheckOff.recorded
        ? KezinEventCardStatus.joined
        : KezinEventCardStatus.full;
  }
  if (item.role == PlanRole.organizer) {
    return item.state == 'published'
        ? KezinEventCardStatus.joined
        : KezinEventCardStatus.requested;
  }
  return switch (item.status) {
    PlanStatus.waitlisted => KezinEventCardStatus.waitlisted,
    PlanStatus.pending => KezinEventCardStatus.requested,
    PlanStatus.missed || PlanStatus.unrecorded => KezinEventCardStatus.full,
    _ => KezinEventCardStatus.joined,
  };
}

String _statusLabel(BuildContext context, PlanItem item) {
  final l10n = context.l10n;
  if (item.isCancelled) {
    final reason = item.cancellationReason;
    return reason == null || reason.isEmpty
        ? l10n.planStatusCancelled
        : l10n.planStatusCancelledWithReason(reason);
  }
  // An own past event is shown as organized with its check-off status,
  // never as "attended" (BRQ-08 S1 step 2, R2, AC10).
  final checkOff = item.checkOff;
  if (item.role == PlanRole.organizer && checkOff != null) {
    return switch (checkOff) {
      PlanCheckOff.recorded => l10n.planStatusAuthorRecorded,
      PlanCheckOff.notRecorded => l10n.planStatusAuthorNotRecorded,
      PlanCheckOff.open => l10n.planStatusAuthor,
    };
  }
  if (item.role == PlanRole.organizer) {
    return switch (item.state) {
      'draft' => l10n.planStatusDraft,
      'under_review' => l10n.planStatusUnderReview,
      _ => l10n.planStatusOrganizing,
    };
  }
  return switch (item.status) {
    PlanStatus.waitlisted => switch (item.waitlistPosition) {
      final position? => l10n.planStatusWaitlistedPosition(position),
      null => l10n.planStatusWaitlisted,
    },
    PlanStatus.pending => l10n.planStatusPending,
    // Past participations (BRQ-08 R1, Q-PLANS-2); "missed" is in the user's
    // own list only, so only they see it.
    PlanStatus.attended => l10n.planStatusAttended,
    PlanStatus.missed => l10n.planStatusMissed,
    PlanStatus.unrecorded => l10n.planStatusUnrecorded,
    _ => l10n.planStatusGoing,
  };
}

/// The chat and the next action on one line under the card; the action moves
/// to the next line when both do not fit (large text, long labels).
class _TileActions extends StatelessWidget {
  const _TileActions({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final action = _nextAction(context, item);
    final hasChat = item.chat != null && !item.isDeviceDraft;
    if (action == null && !hasChat) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: KezinSpacing.spacing8,
      runSpacing: KezinSpacing.spacing8,
      children: [
        if (hasChat) _ChatEntry(item: item),
        if (action != null)
          KezinButton(
            label: action.label,
            size: KezinButtonSize.small,
            expand: false,
            onPressed: () => unawaited(context.router.pushPath(action.path)),
          ),
      ],
    );
  }
}

/// "I'm coming", "Show QR", "Scan QR" (BRQ-08 S1 step 1) and «Отметить, кто
/// был» of an own event until end + 24 h (S1 step 2, R2); null when there is
/// nothing to do. "I'm coming" is confirmed on the event page; the QR and
/// check-off screens are opened by path (`ClientAttendancePaths`).
({String label, String path})? _nextAction(
  BuildContext context,
  PlanItem item,
) {
  final l10n = context.l10n;
  final checkOff =
      item.nextAction == PlanNextAction.checkOff ||
      (item.role == PlanRole.organizer && item.checkOff == PlanCheckOff.open);
  if (checkOff) {
    return (
      label: l10n.planActionCheckOff,
      path: ClientAttendancePaths.checkOffOf(item.eventId),
    );
  }
  return switch (item.nextAction) {
    PlanNextAction.confirmAttendance => (
      label: l10n.planActionConfirm,
      path: ClientEventsPaths.eventPageOf(item.eventId),
    ),
    PlanNextAction.showQr => (
      label: l10n.planActionShowQr,
      path: ClientAttendancePaths.eventQrOf(item.eventId),
    ),
    PlanNextAction.scanQr => (
      label: l10n.planActionScanQr,
      path: ClientAttendancePaths.scannerOf(item.eventId),
    ),
    _ => null,
  };
}

/// The chat entry of an item (BRQ-08 S1 steps 3-4, A10, AC12, AC13): only
/// when the server gives the item a chat entry (Organizer or joined
/// participant of a Published, Completed or Cancelled event). Shows the
/// unread count of the [ChatUnreadTracker] the chat module feeds, the list's
/// count while the tracker does not know the chat yet, and no count for a
/// read-only chat (BRQ-09 R3). Opens the chat by path (`ClientChatsPaths`).
class _ChatEntry extends StatelessWidget {
  const _ChatEntry({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final chat = item.chat;
    if (chat == null || item.isDeviceDraft) return const SizedBox.shrink();
    final router = context.router;
    final path = ClientChatsPaths.chatOf(item.eventId);
    final di = context.di;
    if (chat.readOnly || !di.isRegistered<ChatUnreadTracker>()) {
      return _ChatButton(
        unread: chat.readOnly ? 0 : chat.unreadCount ?? 0,
        onPressed: () => unawaited(router.pushPath(path)),
      );
    }
    final tracker = di<ChatUnreadTracker>();
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => _ChatButton(
        unread: tracker.countFor(item.eventId) ?? chat.unreadCount ?? 0,
        onPressed: () => unawaited(router.pushPath(path)),
      ),
    );
  }
}

/// "Chat" or "Chat · 3", capped at "99+" (BRQ-08 R7).
class _ChatButton extends StatelessWidget {
  const _ChatButton({required this.unread, required this.onPressed});

  final int unread;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinButton(
      label: unread > 0
          ? l10n.planChatEntryUnread(unread > 99 ? '99+' : '$unread')
          : l10n.planChatEntry,
      type: KezinButtonType.text,
      size: KezinButtonSize.small,
      leadingIcon: KezinIcons.chatsOutline,
      expand: false,
      onPressed: onPressed,
    );
  }
}
