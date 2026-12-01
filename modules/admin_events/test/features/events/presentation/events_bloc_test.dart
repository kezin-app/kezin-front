import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart';
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/event_fixtures.dart';

class _MockList extends Mock implements ListEventsUseCase {}

class _MockGet extends Mock implements GetEventUseCase {}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  setUpAll(() => registerFallbackValue(const ListEventsParams()));

  group('EventsBloc', () {
    late _MockList list;

    setUp(() {
      list = _MockList();
      when(() => list(any())).thenAnswer(
        (_) async => Right(eventPage([eventSummary()], pages: 3)),
      );
    });

    blocTest<EventsBloc, EventsState>(
      'loads the first page with the default sort',
      build: () => EventsBloc(list, now: () => fixtureNow),
      act: (bloc) => bloc.add(const EventsStartedEvent()),
      expect: () => [
        isA<EventsState>().having((s) => s.status.isLoading, 'loading', true),
        isA<EventsState>()
            .having((s) => s.items, 'items', hasLength(1))
            .having((s) => s.totalPages, 'pages', 3)
            .having((s) => s.loadedAt, 'loadedAt', fixtureNow),
      ],
      verify: (_) => verify(() => list(const ListEventsParams())).called(1),
    );

    blocTest<EventsBloc, EventsState>(
      'a new search goes back to the first page',
      build: () => EventsBloc(list, now: () => fixtureNow),
      seed: () => const EventsState(page: 3),
      act: (bloc) => bloc.add(
        const EventsFilterChangedEvent(EventFilter(query: 'yoga')),
      ),
      verify: (_) => verify(
        () => list(
          const ListEventsParams(filter: EventFilter(query: 'yoga')),
        ),
      ).called(1),
    );

    blocTest<EventsBloc, EventsState>(
      'a sorted column flips the direction and starts at the first page',
      build: () => EventsBloc(list, now: () => fixtureNow),
      seed: () => const EventsState(page: 2),
      act: (bloc) => bloc
        ..add(const EventsSortChangedEvent(EventSortKey.startAt))
        ..add(const EventsSortChangedEvent(EventSortKey.reviewDueAt)),
      verify: (_) {
        verify(
          () => list(
            const ListEventsParams(filter: EventFilter(ascending: true)),
          ),
        ).called(1);
        verify(
          () => list(
            const ListEventsParams(
              filter: EventFilter(
                sortKey: EventSortKey.reviewDueAt,
                ascending: true,
              ),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<EventsBloc, EventsState>(
      'a page change reads that page with the same filter',
      build: () => EventsBloc(list, now: () => fixtureNow),
      act: (bloc) => bloc.add(const EventsPageChangedEvent(2)),
      verify: (_) =>
          verify(() => list(const ListEventsParams(page: 2))).called(1),
    );

    blocTest<EventsBloc, EventsState>(
      'a failed reload keeps the loaded page and carries the failure',
      build: () {
        when(() => list(any())).thenAnswer(
          (_) async => Left(_failure(403, 'FORBIDDEN')),
        );
        return EventsBloc(list, now: () => fixtureNow);
      },
      seed: () => EventsState(items: [eventSummary()], totalItems: 1),
      act: (bloc) => bloc.add(const EventsRefreshedEvent()),
      expect: () => [
        isA<EventsState>().having((s) => s.status.isLoading, 'loading', true),
        isA<EventsState>()
            .having((s) => s.failure, 'failure', isNotNull)
            .having((s) => s.items, 'items', hasLength(1)),
      ],
    );
  });

  group('EventBloc', () {
    late _MockGet get;

    setUp(() => get = _MockGet());

    blocTest<EventBloc, EventState>(
      'opens the card of an event',
      build: () {
        when(() => get('event-1')).thenAnswer((_) async => Right(staffEvent()));
        return EventBloc(get, now: () => fixtureNow);
      },
      act: (bloc) => bloc.add(const EventStartedEvent('event-1')),
      expect: () => [
        isA<EventState>().having((s) => s.status.isLoading, 'loading', true),
        isA<EventState>()
            .having((s) => s.event?.eventId, 'event', 'event-1')
            .having((s) => s.loadedAt, 'loadedAt', fixtureNow),
      ],
    );

    blocTest<EventBloc, EventState>(
      'a failed refresh keeps the card on screen',
      build: () {
        when(() => get('event-1')).thenAnswer(
          (_) async => Left(_failure(404, 'EVENT_NOT_FOUND')),
        );
        return EventBloc(get, now: () => fixtureNow);
      },
      seed: () => EventState(event: staffEvent()),
      act: (bloc) => bloc
        ..add(const EventStartedEvent('event-1'))
        ..add(const EventRefreshedEvent()),
      expect: () => [
        isA<EventState>().having((s) => s.status.isLoading, 'loading', true),
        isA<EventState>()
            .having((s) => s.failure, 'failure', isNotNull)
            .having((s) => s.event, 'event', isNotNull),
        isA<EventState>().having((s) => s.status.isLoading, 'loading', true),
        isA<EventState>().having((s) => s.failure, 'failure', isNotNull),
      ],
    );
  });
}
