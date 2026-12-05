import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// One item of My events: the event card with its status and, under it, the
/// next action and the chat entry (BRQ-08 S1). Tapping the card opens the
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
          cover: coverUrl == null ? null : NetworkImage(coverUrl),
          coverAlt: item.coverAlt,
          location: item.placeName,
          onTap: () => item.isDeviceDraft
              ? context.openClientRoute(const CreateEventRouteContract())
              : context.openClientRoute(EventRouteContract(item.eventId)),
        ),
        _NextAction(item: item),
        _ChatEntry(item: item),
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

/// "I'm coming", "Show QR", "Scan QR" (BRQ-08 S1 step 1) and «Отметить, кто
/// был» of an own event until end + 24 h (S1 step 2, R2). "I'm coming" is
/// confirmed on the event page; the QR and check-off screens belong to Epic
/// 108 and show once the client app registers them.
class _NextAction extends StatelessWidget {
  const _NextAction({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    final event = EventRouteContract(item.eventId);
    final checkOff =
        item.nextAction == PlanNextAction.checkOff ||
        (item.role == PlanRole.organizer && item.checkOff == PlanCheckOff.open);
    final action = checkOff
        ? (l10n.planActionCheckOff, EventCheckOffRouteContract(item.eventId))
        : switch (item.nextAction) {
            PlanNextAction.confirmAttendance => (l10n.planActionConfirm, event),
            PlanNextAction.showQr => (
              l10n.planActionShowQr,
              EventQrRouteContract(item.eventId),
            ),
            PlanNextAction.scanQr => (
              l10n.planActionScanQr,
              EventScannerRouteContract(item.eventId),
            ),
            _ => null,
          };
    if (action == null || !registry.canOpen(action.$2)) {
      return const SizedBox.shrink();
    }
    return KezinButton(
      label: action.$1,
      type: KezinButtonType.secondary,
      size: KezinButtonSize.small,
      onPressed: () => registry.open(action.$2),
    );
  }
}

/// The chat entry of an item (BRQ-08 S1 steps 3-4, A10, AC12, AC13): only
/// when the server gives the item a chat entry (Organizer or joined
/// participant of a Published, Completed or Cancelled event). Shows the
/// unread count of the [ChatUnreadTracker] the chat module feeds, the list's
/// count while the tracker does not know the chat yet, and no count for a
/// read-only chat (BRQ-09 R3). Opens the chat through [ChatRouteContract].
class _ChatEntry extends StatelessWidget {
  const _ChatEntry({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final chat = item.chat;
    if (chat == null || item.isDeviceDraft) return const SizedBox.shrink();
    final contract = ChatRouteContract(item.eventId);
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    if (!registry.canOpen(contract)) return const SizedBox.shrink();
    final di = context.di;
    if (chat.readOnly || !di.isRegistered<ChatUnreadTracker>()) {
      return _ChatButton(
        unread: chat.readOnly ? 0 : chat.unreadCount ?? 0,
        onPressed: () => registry.open(contract),
      );
    }
    final tracker = di<ChatUnreadTracker>();
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => _ChatButton(
        unread: tracker.countFor(item.eventId) ?? chat.unreadCount ?? 0,
        onPressed: () => registry.open(contract),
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
      type: KezinButtonType.outlined,
      size: KezinButtonSize.small,
      onPressed: onPressed,
    );
  }
}
