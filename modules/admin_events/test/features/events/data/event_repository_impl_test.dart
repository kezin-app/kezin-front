import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/repositories/event_repository_impl.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/event_fixtures.dart';

class _MockSource extends Mock implements EventRemoteDataSource {}

void main() {
  late _MockSource source;
  late EventRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue('');
    registerFallbackValue(
      api.AdminUsersListAccountDeletionsSortingMethod.asc,
    );
  });

  setUp(() {
    source = _MockSource();
    repository = EventRepositoryImpl(source);
  });

  test('sends the search, the filters and the sort to the client', () async {
    when(
      () => source.list(
        pageNumber: any(named: 'pageNumber'),
        limit: any(named: 'limit'),
        sortKey: any(named: 'sortKey'),
        sortingMethod: any(named: 'sortingMethod'),
        query: any(named: 'query'),
        organizerId: any(named: 'organizerId'),
        state: any(named: 'state'),
        type: any(named: 'type'),
        postReviewFlagged: any(named: 'postReviewFlagged'),
        startFrom: any(named: 'startFrom'),
        startTo: any(named: 'startTo'),
      ),
    ).thenAnswer(
      (_) async => const api.AdminEventPageResponse(
        items: [],
        pagination: api.PaginationMeta(
          page: 2,
          limit: 20,
          totalItems: 0,
          totalPages: 0,
          hasNext: false,
          hasPrevious: true,
        ),
      ),
    );

    final result = await repository.list(
      page: 2,
      filter: EventFilter(
        query: 'chess',
        state: EventLifecycle.hidden,
        kind: EventKind.private,
        postReviewFlagged: true,
        startFrom: fixtureNow,
        sortKey: EventSortKey.reviewDueAt,
        ascending: true,
      ),
    );

    verify(
      () => source.list(
        pageNumber: 2,
        limit: 20,
        sortKey: 'review_due_at',
        sortingMethod: api.AdminUsersListAccountDeletionsSortingMethod.asc,
        query: 'chess',
        state: api.EventState.hidden,
        type: api.EventType.private,
        postReviewFlagged: true,
        startFrom: fixtureNow,
      ),
    ).called(1);
    expect(result.fold((_) => null, (page) => page.totalPages), 1);
  });

  test('maps the card of the seed with every field', () async {
    final seeded = FakeEventSeed.build(fixtureNow).firstWhere(
      (event) => event.eventId == FakeEventSeed.cancelled,
    );
    when(() => source.get(any())).thenAnswer((_) async => seeded);

    final result = await repository.get(FakeEventSeed.cancelled);

    final event = result.fold<StaffEvent?>((_) => null, (value) => value);
    expect(event?.state, EventLifecycle.cancelled);
    expect(event?.cancellation?.cancelledBy, EventCancelledBy.organizer);
    expect(event?.cancellation?.countedInReputation, isTrue);
    expect(event?.hasAttendanceTab, isFalse);
    expect(event?.transitions.last.toState, EventLifecycle.cancelled);
  });

  test('turns an error status into a failure with its code', () async {
    when(() => source.get(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/events/x',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      ),
    );

    final result = await repository.get('x');

    expect(
      result.fold(
        (failure) => failure is api.AdminApiFailure ? failure.errorCode : null,
        (_) => null,
      ),
      'EVENT_NOT_FOUND',
    );
  });
}
