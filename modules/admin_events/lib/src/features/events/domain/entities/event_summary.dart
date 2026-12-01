import 'package:equatable/equatable.dart';

/// Public or Private Event (BRQ-04); both are listed to staff (BRQ-13 S3).
enum EventKind { public, private }

/// The state of an event as the server reports it (BRQ-04 4.6).
enum EventLifecycle {
  draft,
  underReview,
  published,
  hidden,
  cancelled,
  completed,
}

/// The columns the list can be sorted by (`start_at` is the server's
/// default, `created_at`, `review_due_at`).
enum EventSortKey {
  startAt('start_at'),
  createdAt('created_at'),
  reviewDueAt('review_due_at');

  const EventSortKey(this.wire);

  final String wire;
}

abstract final class EventRules {
  static const pageSize = 20;

  /// The search text is an event id or a title, up to 80 characters.
  static const queryMaxLength = 80;
}

/// One row of the event lookup (BRQ-13 S3 steps 1-2, R3, A1). Every time
/// and flag is the server's; the client computes no deadline.
class EventSummary extends Equatable {
  const EventSummary({
    required this.eventId,
    required this.title,
    required this.kind,
    required this.state,
    required this.categoryName,
    required this.organizerId,
    required this.organizerName,
    required this.organizerDeleted,
    required this.startAt,
    required this.endAt,
    required this.capacity,
    required this.goingCount,
    required this.alwaysReview,
    required this.postReviewFlagged,
    required this.reviewDueAt,
    required this.removedAt,
    required this.createdAt,
  });

  final String eventId;
  final String title;
  final EventKind kind;
  final EventLifecycle state;
  final String categoryName;
  final String organizerId;
  final String organizerName;
  final bool organizerDeleted;
  final DateTime startAt;
  final DateTime endAt;
  final int capacity;
  final int goingCount;
  final bool alwaysReview;
  final bool postReviewFlagged;

  /// The review deadline the server sent, or null when no review is open.
  final DateTime? reviewDueAt;
  final DateTime? removedAt;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    eventId,
    title,
    kind,
    state,
    categoryName,
    organizerId,
    organizerName,
    organizerDeleted,
    startAt,
    endAt,
    capacity,
    goingCount,
    alwaysReview,
    postReviewFlagged,
    reviewDueAt,
    removedAt,
    createdAt,
  ];
}

class EventSummaryPage extends Equatable {
  const EventSummaryPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<EventSummary> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}

/// What the lookup asks for: a search text (event id or title), an
/// Organizer, a state, a kind, the post-review flag, a start range and the
/// sort (BRQ-13 S3 steps 1-2). Sorting by the review due time starts
/// ascending (the soonest first), the others newest first.
class EventFilter extends Equatable {
  const EventFilter({
    this.query = '',
    this.organizerId = '',
    this.state,
    this.kind,
    this.postReviewFlagged = false,
    this.startFrom,
    this.startTo,
    this.sortKey = EventSortKey.startAt,
    this.ascending = false,
  });

  static const none = EventFilter();

  final String query;

  /// A user id; empty means any Organizer.
  final String organizerId;
  final EventLifecycle? state;
  final EventKind? kind;
  final bool postReviewFlagged;
  final DateTime? startFrom;
  final DateTime? startTo;
  final EventSortKey sortKey;
  final bool ascending;

  /// The number of narrowing filters (not the search text or the sort).
  int get activeCount =>
      (organizerId.isEmpty ? 0 : 1) +
      (state == null ? 0 : 1) +
      (kind == null ? 0 : 1) +
      (postReviewFlagged ? 1 : 0) +
      (startFrom == null && startTo == null ? 0 : 1);

  bool get isActive => activeCount > 0 || query.isNotEmpty;

  EventFilter copyWith({
    String? query,
    String? organizerId,
    EventLifecycle? state,
    bool clearState = false,
    EventKind? kind,
    bool clearKind = false,
    bool? postReviewFlagged,
    DateTime? startFrom,
    DateTime? startTo,
    bool clearRange = false,
    EventSortKey? sortKey,
    bool? ascending,
  }) => EventFilter(
    query: query ?? this.query,
    organizerId: organizerId ?? this.organizerId,
    state: clearState ? null : state ?? this.state,
    kind: clearKind ? null : kind ?? this.kind,
    postReviewFlagged: postReviewFlagged ?? this.postReviewFlagged,
    startFrom: clearRange ? null : startFrom ?? this.startFrom,
    startTo: clearRange ? null : startTo ?? this.startTo,
    sortKey: sortKey ?? this.sortKey,
    ascending: ascending ?? this.ascending,
  );

  /// This filter sorted by [key]: the same column flips the direction, a
  /// new one starts at its natural direction.
  EventFilter sortedBy(EventSortKey key) => key == sortKey
      ? copyWith(ascending: !ascending)
      : copyWith(
          sortKey: key,
          ascending: key == EventSortKey.reviewDueAt,
        );

  @override
  List<Object?> get props => [
    query,
    organizerId,
    state,
    kind,
    postReviewFlagged,
    startFrom,
    startTo,
    sortKey,
    ascending,
  ];
}
