import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_event_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/event_fixtures.dart';

String? _code(DioException error) {
  final data = error.response?.data;
  return data is Map ? (data['details'] as Map)['error_code'] as String? : null;
}

void main() {
  late FakeEventRemoteDataSource source;

  setUp(
    () => source = FakeEventRemoteDataSource.withStore(
      FakeEventStore.withClock(() => fixtureNow),
    ),
  );

  Future<AdminEventPageResponse> list({
    int page = 1,
    String sortKey = 'start_at',
    AdminUsersListAccountDeletionsSortingMethod method =
        AdminUsersListAccountDeletionsSortingMethod.asc,
    String? query,
    String? organizerId,
    EventState? state,
    EventType? type,
    bool? flagged,
    DateTime? from,
    DateTime? to,
  }) => source.list(
    pageNumber: page,
    limit: 20,
    sortKey: sortKey,
    sortingMethod: method,
    query: query,
    organizerId: organizerId,
    state: state,
    type: type,
    postReviewFlagged: flagged,
    startFrom: from,
    startTo: to,
  );

  test('pages the whole seed 20 at a time', () async {
    final first = await list();
    final second = await list(page: 2);

    expect(first.pagination.totalItems, FakeEventSeed.total);
    expect(first.pagination.totalPages, 2);
    expect(first.items, hasLength(20));
    expect(second.items, hasLength(FakeEventSeed.total - 20));
  });

  test('finds an event by its exact id', () async {
    final page = await list(query: FakeEventSeed.hidden);

    expect(page.items.map((item) => item.eventId), [FakeEventSeed.hidden]);
  });

  test('finds events by a part of the title, ignoring case', () async {
    final page = await list(query: 'YOGA');

    expect(page.items.single.title, 'Yoga in the park');
  });

  test('narrows by Organizer, state and kind', () async {
    expect(
      (await list(organizerId: FakeEventSeed.dana.id)).items.every(
        (item) => item.organizer.userId == FakeEventSeed.dana.id,
      ),
      isTrue,
    );
    expect(
      (await list(state: EventState.underReview)).items.map((i) => i.eventId),
      containsAll([FakeEventSeed.inReview, FakeEventSeed.genderRestricted]),
    );
    expect(
      (await list(type: EventType.private)).items.single.eventId,
      FakeEventSeed.privateEvent,
    );
  });

  test('narrows to events flagged after publication', () async {
    final page = await list(flagged: true);

    expect(page.items.single.eventId, FakeEventSeed.flagged);
    expect(page.items.single.postReviewFlagged, isTrue);
  });

  test('narrows by the start range', () async {
    final page = await list(
      from: fixtureNow.add(const Duration(days: 1)),
      to: fixtureNow.add(const Duration(days: 3, hours: 1)),
    );

    expect(
      page.items.map((item) => item.eventId),
      containsAll([FakeEventSeed.upcoming, FakeEventSeed.privateEvent]),
    );
    expect(
      page.items.every(
        (item) =>
            !item.startAt.isBefore(fixtureNow.add(const Duration(days: 1))),
      ),
      isTrue,
    );
  });

  test('sorts by start in both directions', () async {
    final asc = await list();
    final desc = await list(
      method: AdminUsersListAccountDeletionsSortingMethod.desc,
    );

    expect(
      asc.items.first.startAt.isBefore(asc.items.last.startAt),
      isTrue,
    );
    expect(
      desc.items.first.startAt.isAfter(desc.items.last.startAt),
      isTrue,
    );
  });

  test('sorts by the review deadline with no deadline last', () async {
    final page = await list(sortKey: 'review_due_at');
    final due = page.items.map((item) => item.reviewDueAt).toList();

    expect(due.take(3).every((value) => value != null), isTrue);
    expect(
      due.whereType<DateTime>().toList(),
      orderedEquals(
        due.whereType<DateTime>().toList()..sort(),
      ),
    );
    expect(due.last, isNull);
  });

  test('an unknown sort key is INVALID_SORT_KEY', () async {
    await expectLater(
      list(sortKey: 'title'),
      throwsA(
        isA<DioException>().having(_code, 'code', 'INVALID_SORT_KEY'),
      ),
    );
  });

  test('the card has every staff field', () async {
    final event = await source.get(FakeEventSeed.inReview);

    expect(event.review.alwaysReview, isTrue);
    expect(event.review.targetDueAt, isNotNull);
    expect(event.review.dueAt, isNotNull);
    expect(event.transitions, isNotEmpty);
  });

  test('a Private Event card has its address', () async {
    final event = await source.get(FakeEventSeed.privateEvent);

    expect(event.type, EventType.private);
    expect(event.location.address.text, contains('flat 12'));
  });

  test('a missing event is EVENT_NOT_FOUND', () async {
    await expectLater(
      source.get('missing'),
      throwsA(
        isA<DioException>().having(_code, 'code', 'EVENT_NOT_FOUND'),
      ),
    );
  });
}
