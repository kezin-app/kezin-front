import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// Kazakhstan's Almaty time is UTC+5 all year (no daylight saving).
const _almatyOffset = Duration(hours: 5);

/// [time] on the Almaty wall clock, as a plain date time.
DateTime almatyTime(DateTime time) => time.toUtc().add(_almatyOffset);

String timeGroupTitle(BuildContext context, FeedTimeGroup group) {
  final l10n = context.l10n;
  return switch (group) {
    FeedTimeGroup.today => l10n.feedTimeGroupToday,
    FeedTimeGroup.tomorrow => l10n.feedTimeGroupTomorrow,
    FeedTimeGroup.thisWeekend => l10n.feedTimeGroupThisWeekend,
    FeedTimeGroup.later => l10n.feedTimeGroupLater,
  };
}

/// The status of a card and the text of its label (BRQ-03 S1.4, A1): what
/// the viewer is first, then cancelled, full ("Waitlist") and seats left.
(KezinEventCardStatus, String) cardStatus(BuildContext context, FeedCard card) {
  final l10n = context.l10n;
  if (card.isCancelled) {
    return (KezinEventCardStatus.cancelled, l10n.feedCardCancelled);
  }
  switch (card.viewerStatus) {
    case FeedViewerStatus.going:
      return (KezinEventCardStatus.joined, l10n.feedCardGoing);
    case FeedViewerStatus.pending:
      return (KezinEventCardStatus.requested, l10n.feedCardRequested);
    case FeedViewerStatus.waitlisted:
      final position = card.waitlistPosition;
      return (
        KezinEventCardStatus.waitlisted,
        position == null
            ? l10n.feedCardWaitlist
            : l10n.feedCardWaitlistPosition(position),
      );
    case FeedViewerStatus.none:
      break;
  }
  final seatsLeft = card.seatsLeft;
  if (card.isFull || seatsLeft == 0) {
    return (KezinEventCardStatus.full, l10n.feedCardWaitlist);
  }
  return (
    KezinEventCardStatus.available,
    seatsLeft == null
        ? l10n.feedCardWaitlist
        : l10n.feedCardSeatsLeft(seatsLeft),
  );
}

/// "Almaty · Medeu · Medeu rink": city, district and place, as given.
String? cardLocation(FeedCard card) {
  final parts = [
    card.cityName,
    card.districtName,
    card.locationLabel,
  ].whereType<String>().where((part) => part.isNotEmpty);
  return parts.isEmpty ? null : parts.join(' · ');
}

/// "7 Nov · 08:00" in Almaty time.
String cardDateTime(BuildContext context, FeedCard card) {
  final locale = Localizations.localeOf(context).toString();
  final start = almatyTime(card.startAt);
  return '${DateFormat.MMMd(locale).format(start)} · '
      '${DateFormat.Hm(locale).format(start)}';
}
