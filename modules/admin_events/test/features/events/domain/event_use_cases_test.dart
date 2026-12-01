import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart';
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/event_fixtures.dart';

class _MockEvents extends Mock implements EventRepository {}

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockEvents events;

  setUpAll(() => registerFallbackValue(EventFilter.none));

  setUp(() {
    events = _MockEvents();
    when(
      () => events.list(
        page: any(named: 'page'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer((_) async => Right(eventPage([eventSummary()])));
  });

  group('ListEventsUseCase', () {
    test('lists with the trimmed search text', () async {
      final result = await ListEventsUseCase(events)(
        const ListEventsParams(filter: EventFilter(query: '  chess  ')),
      );

      expect(result.isRight(), isTrue);
      final filter =
          verify(
                () => events.list(page: 1, filter: captureAny(named: 'filter')),
              ).captured.single
              as EventFilter;
      expect(filter.query, 'chess');
    });

    test('a page below 1 reads the first', () async {
      await ListEventsUseCase(events)(const ListEventsParams(page: 0));

      verify(() => events.list(page: 1, filter: EventFilter.none)).called(1);
    });

    test(
      'a search text over 80 characters is refused before any request',
      () async {
        final result = await ListEventsUseCase(events)(
          ListEventsParams(filter: EventFilter(query: 'a' * 81)),
        );

        expect(_code(result), 'VALIDATION_ERROR');
        verifyNever(
          () => events.list(
            page: any(named: 'page'),
            filter: any(named: 'filter'),
          ),
        );
      },
    );

    test(
      'an Organizer that is not an id is refused before any request',
      () async {
        final result = await ListEventsUseCase(events)(
          const ListEventsParams(filter: EventFilter(organizerId: 'marat')),
        );

        expect(_code(result), 'VALIDATION_ERROR');
        verifyNever(
          () => events.list(
            page: any(named: 'page'),
            filter: any(named: 'filter'),
          ),
        );
      },
    );

    test('an Organizer id is accepted', () async {
      final result = await ListEventsUseCase(events)(
        const ListEventsParams(
          filter: EventFilter(
            organizerId: '10000000-0000-4000-8000-000000000001',
          ),
        ),
      );

      expect(result.isRight(), isTrue);
    });

    test('a range that ends before it starts is refused', () async {
      final result = await ListEventsUseCase(events)(
        ListEventsParams(
          filter: EventFilter(
            startFrom: DateTime(2026, 12, 5),
            startTo: DateTime(2026, 12),
          ),
        ),
      );

      expect(_code(result), 'VALIDATION_ERROR');
    });

    test('a failure of the server comes back as it is', () async {
      const failure = AdminApiFailure(
        source: 'test',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
        details: FailureDetails(statusCode: 403),
      );
      when(
        () => events.list(
          page: any(named: 'page'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async => const Left(failure));

      final result = await ListEventsUseCase(events)(const ListEventsParams());

      expect(result, const Left<Failure, EventSummaryPage>(failure));
    });
  });

  group('GetEventUseCase', () {
    test('reads the card of the event', () async {
      when(
        () => events.get('event-1'),
      ).thenAnswer((_) async => Right(staffEvent()));

      final result = await GetEventUseCase(events)('event-1');

      expect(result.fold((_) => null, (event) => event.eventId), 'event-1');
    });

    test('a missing event comes back as a failure', () async {
      const failure = AdminApiFailure(
        source: 'test',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
        details: FailureDetails(statusCode: 404),
      );
      when(() => events.get('x')).thenAnswer((_) async => const Left(failure));

      final result = await GetEventUseCase(events)('x');

      expect(_code(result), 'EVENT_NOT_FOUND');
    });
  });
}
