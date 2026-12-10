// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for the staff event operations until the events
/// backend serves them. It plays the server: it finds events by id (exact)
/// or title, Organizer, state, kind, the post-review flag and a start range,
/// sorts by `start_at`, `created_at` or `review_due_at` (an unknown key is
/// `INVALID_SORT_KEY`), pages the result and answers a missing event with
/// `EVENT_NOT_FOUND` (BRQ-13 S3 steps 1-2, R3, A1).
class FakeEventRemoteDataSource implements EventRemoteDataSource {
  FakeEventRemoteDataSource(FakeEventStore store)
    : this.withStore(store, delay: const Duration(milliseconds: 300));

  @visibleForTesting
  FakeEventRemoteDataSource.withStore(
    this._store, {
    this.delay = Duration.zero,
  });

  final FakeEventStore _store;
  final Duration delay;

  static const _path = '/v1/admin/events';

  /// The operations a widget test can hold, count and fail through
  /// `FakeCallControl`.
  static const listOp = 'events.list';
  static const getOp = 'events.get';

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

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
    await _wait(listOp);
    if (!const {'start_at', 'created_at', 'review_due_at'}.contains(sortKey)) {
      throw fakeAdminApiError(
        path: _path,
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final text = query?.trim().toLowerCase();
    final matches = [
      for (final event in _store.events)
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
    await _wait(getOp);
    final event = _store.find(eventId);
    if (event == null) {
      throw fakeAdminApiError(
        path: '$_path/$eventId',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    return event;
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
