import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// One item of My events: the event card with its status and, under it, the
/// next action (BRQ-08 S1). Tapping the card opens the event page, or the
/// event form for the Draft of this device (BRQ-04 S1.3).
class PlanEventTile extends StatelessWidget {
  const PlanEventTile({required this.item, super.key});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = item.startAt;
    final wall = start == null ? null : start.toUtc().add(_almatyOffset);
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
      ],
    );
  }

  static const _almatyOffset = Duration(hours: 5);
}

KezinEventCardStatus _cardStatus(PlanItem item) {
  if (item.isCancelled) return KezinEventCardStatus.cancelled;
  if (item.role == PlanRole.organizer) {
    return item.state == 'published'
        ? KezinEventCardStatus.joined
        : KezinEventCardStatus.requested;
  }
  return switch (item.status) {
    PlanStatus.waitlisted => KezinEventCardStatus.waitlisted,
    PlanStatus.pending => KezinEventCardStatus.requested,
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
    _ => l10n.planStatusGoing,
  };
}

/// "I'm coming", "Show QR" and "Scan QR" (BRQ-08 S1 step 1). "I'm coming" is
/// confirmed on the event page; the QR screens belong to Epic 108 and show
/// once the client app registers them.
class _NextAction extends StatelessWidget {
  const _NextAction({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    final event = EventRouteContract(item.eventId);
    final (String, ClientRouteContract)? action = switch (item.nextAction) {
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
