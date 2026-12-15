import 'dart:async';

import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_format.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// A card of the feed on the shared `KezinEventCard` (BRQ-03 S1.4, R9):
/// cover, category, title, date and time, place, "(joined + 1) of capacity"
/// (D-4), restriction label, organizer and Commercial badge. Tapping it
/// opens the event page; tapping the organizer opens the profile route,
/// which a guest meets as the registration wall, with no profile request
/// (BRQ-03 AC10). The Save toggle (BRQ-03 S1.4, A5) goes through the
/// [FeedSaveBloc] above it; a guest's tap opens the auth wall with the
/// pending `save` action (BRQ-01 S2, AC4).
class FeedCardTile extends StatelessWidget {
  const FeedCardTile({
    required this.card,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final FeedCard card;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final start = almatyTime(card.startAt);
    final (status, statusLabel) = cardStatus(context, card);
    final organizer = card.organizer;
    final participants = card.participants;
    final capacity = card.capacity;
    final rate = organizer?.attendanceRatePercent;
    final cover = card.cover;
    final avatar = organizer?.avatar;
    final loadedSaved = card.isSaved;
    final saved = context.select<FeedSaveBloc, bool>(
      (bloc) => bloc.state.saved[card.eventId] ?? loadedSaved ?? false,
    );
    return KezinEventCard(
      title: card.title,
      dateTime: cardDateTime(context, card),
      day: DateFormat.d(locale).format(start),
      month: DateFormat.MMM(locale).format(start),
      weekday: DateFormat.E(locale).format(start),
      status: status,
      statusLabel: statusLabel,
      cover: cover == null ? null : _image(context, cover.url, 96),
      coverAlt: cover?.altText,
      categoryLabel: card.categoryName,
      restrictionLabel: card.restrictionLabel,
      location: cardLocation(card),
      participants: participants == null || capacity == null
          ? null
          : l10n.feedCardParticipants(participants, capacity),
      organizerName: organizer?.name,
      organizerAvatar: avatar == null ? null : _image(context, avatar.url, 32),
      organizerStats: organizer == null
          ? null
          : l10n.feedCardOrganizerStats(
              organizer.eventsCreated,
              rate == null
                  ? l10n.feedCardAttendanceNone
                  : l10n.feedCardAttendanceValue(rate),
            ),
      commercialLabel: organizer != null && organizer.isCommercial
          ? l10n.feedCardCommercial
          : null,
      onOrganizerTap: organizer == null
          ? null
          : () => onOpenOrganizer(organizer.userId),
      saved: saved,
      onSaveChanged: loadedSaved == null
          ? (_) => unawaited(
              context.startSignIn(
                intent: PendingAction(
                  type: PendingAction.saveEventType,
                  eventId: card.eventId,
                ),
              ),
            )
          : (value) => context.read<FeedSaveBloc>().add(
              FeedSaveEvent.toggled(card.eventId, saved: value),
            ),
      onTap: () => unawaited(Future.sync(() => onOpenEvent(card.eventId))),
    );
  }

  ImageProvider? _image(BuildContext context, String url, double width) =>
      resolveMediaImage(
        url,
        baseUrl: Env.api.url,
        version: url,
        maxWidth: mediaDecodeSize(context, width),
      );
}
