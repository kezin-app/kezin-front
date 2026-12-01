import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventFilter', () {
    test('counts only the narrowing filters', () {
      expect(EventFilter.none.activeCount, 0);
      expect(EventFilter.none.isActive, isFalse);
      final filter = EventFilter(
        query: 'chess',
        organizerId: 'x',
        state: EventLifecycle.hidden,
        kind: EventKind.private,
        postReviewFlagged: true,
        startFrom: DateTime(2026, 12),
      );
      expect(filter.activeCount, 5);
      expect(const EventFilter(query: 'chess').activeCount, 0);
      expect(const EventFilter(query: 'chess').isActive, isTrue);
    });

    test('sorting by a new column starts at its natural direction', () {
      final byReview = EventFilter.none.sortedBy(EventSortKey.reviewDueAt);
      expect(byReview.sortKey, EventSortKey.reviewDueAt);
      expect(byReview.ascending, isTrue);
      final byCreated = byReview.sortedBy(EventSortKey.createdAt);
      expect(byCreated.sortKey, EventSortKey.createdAt);
      expect(byCreated.ascending, isFalse);
    });

    test('sorting by the same column flips the direction', () {
      final flipped = EventFilter.none.sortedBy(EventSortKey.startAt);
      expect(flipped.sortKey, EventSortKey.startAt);
      expect(flipped.ascending, isTrue);
      expect(flipped.sortedBy(EventSortKey.startAt).ascending, isFalse);
    });

    test('the wire names are the contract sort keys', () {
      expect(
        EventSortKey.values.map((key) => key.wire),
        ['start_at', 'created_at', 'review_due_at'],
      );
    });
  });
}
