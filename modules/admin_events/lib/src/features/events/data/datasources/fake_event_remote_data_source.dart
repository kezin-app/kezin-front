import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_events/src/common/data/fakes/fake_event_seed.dart';
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// A seeded stand-in for the staff event operations until the events
/// backend serves them. It plays the server: it finds events by id (exact)
/// or title, Organizer, state, kind, the post-review flag and a start range,
/// sorts by `start_at`, `created_at` or `review_due_at` (an unknown key is
/// `INVALID_SORT_KEY`), pages the result and answers a missing event with
/// `EVENT_NOT_FOUND` (BRQ-13 S3 steps 1-2, R3, A1).
@Singleton(as: EventRemoteDataSource)
class FakeEventRemoteDataSource implements EventRemoteDataSource {
  FakeEventRemoteDataSource()
    : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeEventRemoteDataSource.withClock(
    DateTime Function() now, {
    this.delay = Duration.zero,
  }) : _events = FakeEventSeed.build(now().toUtc());

  final Duration delay;
  final List<AdminEventResponse> _events;

  static const _path = '/v1/admin/events';

  @override
  Future<AdminEventPageResponse> list({
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    String? query,
    String? organizerId,
    EventState? state,
    EventType? type,
    bool? postReviewFlagged,
    DateTime? startFrom,
    DateTime? startTo,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (!const {'start_at', 'created_at', 'review_due_at'}.contains(sortKey)) {
      throw fakeAdminApiError(
        path: _path,
        method: 'GET',
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final text = query?.trim().toLowerCase();
    final matches = [
      for (final event in _events)
        if ((text == null ||
                text.isEmpty ||
                event.eventId == text ||
                event.title.toLowerCase().contains(text)) &&
            (organizerId == null || event.organizer.userId == organizerId) &&
            (state == null || event.state == state) &&
            (type == null || event.type == type) &&
            (postReviewFlagged != true || event.review.postReviewFlagged) &&
            (startFrom == null || !event.startAt.isBefore(startFrom)) &&
            (startTo == null || !event.startAt.isAfter(startTo)))
          event,
    ];
    DateTime? keyOf(AdminEventResponse event) => switch (sortKey) {
      'created_at' => event.createdAt,
      'review_due_at' => event.review.dueAt,
      _ => event.startAt,
    };
    matches.sort((a, b) {
      final left = keyOf(a);
      final right = keyOf(b);
      // No review deadline sorts last either way.
      if (left == null || right == null) {
        return left == right ? 0 : (left == null ? 1 : -1);
      }
      final order = left.compareTo(right);
      return sortingMethod == AdminUsersListAccountDeletionsSortingMethod.asc
          ? order
          : -order;
    });
    final pages = matches.isEmpty ? 1 : (matches.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminEventPageResponse(
      items: [
        for (final event in matches.skip((page - 1) * limit).take(limit))
          _item(event),
      ],
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: matches.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminEventResponse> get(String eventId) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final index = _events.indexWhere((event) => event.eventId == eventId);
    if (index < 0) {
      throw fakeAdminApiError(
        path: '$_path/$eventId',
        method: 'GET',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    return _events[index];
  }

  AdminEventListItem _item(AdminEventResponse event) => AdminEventListItem(
    eventId: event.eventId,
    title: event.title,
    type: event.type,
    state: event.state,
    category: event.category,
    organizer: event.organizer,
    startAt: event.startAt,
    endAt: event.endAt,
    capacity: event.capacity,
    goingCount: event.counts.goingCount,
    alwaysReview: event.review.alwaysReview,
    postReviewFlagged: event.review.postReviewFlagged,
    reviewDueAt: event.review.dueAt,
    removedAt: event.removedAt,
    createdAt: event.createdAt,
  );
}
