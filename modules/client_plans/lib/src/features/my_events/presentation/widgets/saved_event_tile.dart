import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// One saved event: the event card with the Save toggle on (Q-SAVE). A
/// cancelled, hidden or ended event shows that state on the card; turning
/// Save off removes the item with "Undo".
class SavedEventTile extends StatelessWidget {
  const SavedEventTile({required this.item, super.key});

  final SavedEvent item;

  static const _almatyOffset = Duration(hours: 5);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wall = item.startAt.toUtc().add(_almatyOffset);
    final coverUrl = item.coverUrl;
    final (status, label) = _status(context, item);
    return KezinEventCard(
      title: item.title,
      dateTime: l10n.planDateTime(wall, wall),
      day: l10n.planDay(wall),
      month: l10n.planMonth(wall),
      weekday: l10n.planWeekday(wall),
      status: status,
      statusLabel: label,
      cover: resolveMediaImage(coverUrl),
      coverAlt: item.coverAlt,
      location: item.location,
      saved: true,
      onSaveChanged: (saved) {
        if (!saved) {
          context.read<SavedEventsBloc>().add(SavedEventsEvent.unsaved(item));
        }
      },
      onTap: () => unawaited(
        context.router.pushPath(ClientEventsPaths.eventPageOf(item.eventId)),
      ),
    );
  }
}

(KezinEventCardStatus, String) _status(BuildContext context, SavedEvent item) {
  final l10n = context.l10n;
  if (item.isCancelled) {
    return (KezinEventCardStatus.cancelled, l10n.planStatusCancelled);
  }
  if (item.isHidden) {
    return (KezinEventCardStatus.full, l10n.planSavedHidden);
  }
  if (item.isEndedAt(clock.now())) {
    return (KezinEventCardStatus.full, l10n.planSavedEnded);
  }
  if (item.going) return (KezinEventCardStatus.joined, l10n.planStatusGoing);
  if (item.isFull) return (KezinEventCardStatus.full, l10n.planSavedFull);
  return (
    KezinEventCardStatus.available,
    l10n.planSavedSeatsLeft(item.seatsLeft),
  );
}
