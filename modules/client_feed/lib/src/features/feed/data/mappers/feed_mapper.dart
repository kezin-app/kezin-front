import 'package:client_feed/src/features/feed/data/api/kezin_feed_api.dart'
    as api;
import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_image.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_organizer.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';

extension EventFeedResponseMapper on api.EventFeedResponse {
  FeedPage toEntity() => FeedPage(
    events: [for (final card in items) card.toEntity()],
    page: pagination.page,
    hasNext: pagination.hasNext,
  );
}

extension on api.EventFeedCard {
  FeedCard toEntity() {
    final organizer = this.organizer;
    final viewer = this.viewer;
    return FeedCard(
      eventId: eventId,
      title: title,
      startAt: startAt,
      endAt: endAt,
      group: FeedTimeGroup.fromKey(timeGroup),
      cover: cover?.toEntity(),
      categoryName: category?.name,
      cityName: city?.name,
      districtName: district?.name,
      locationLabel: locationLabel,
      capacity: capacity,
      joinedCount: joinedCount,
      isFull: isFull ?? false,
      isCancelled: state == 'cancelled',
      restrictionLabel: restriction(restrictionLabel),
      // A deleted organizer has no name to show.
      organizer: organizer == null || (organizer.person.isDeleted ?? false)
          ? null
          : organizer.toEntity(),
      viewerStatus: FeedViewerStatus.fromKey(
        viewer?.participationStatus,
        waitlistPosition: viewer?.waitlistPosition,
      ),
      waitlistPosition: viewer?.waitlistPosition,
      isSaved: viewer == null ? null : viewer.isSaved ?? false,
    );
  }
}

String? restriction(String? label) =>
    label == null || label.isEmpty ? null : label;

extension on api.MediaImage {
  FeedImage toEntity() => FeedImage(url: url, altText: altText);
}

extension on api.EventOrganizer {
  FeedOrganizer toEntity() => FeedOrganizer(
    userId: person.userId,
    name: person.displayName,
    avatar: person.avatar?.toEntity(),
    isCommercial: isCommercial ?? false,
    eventsCreated: eventsCreated ?? 0,
    attendanceRatePercent: attendanceRatePercent,
  );
}
