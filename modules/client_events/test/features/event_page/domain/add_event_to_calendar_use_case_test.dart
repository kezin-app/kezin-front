import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_params.dart';
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCalendar extends Mock implements DeviceCalendar {}

EventPageDetail _event({
  String type = 'public',
  String audience = 'member',
  DateTime? endAt,
}) => EventPageDetail(
  eventId: 'e-1',
  title: 'Morning run',
  state: EventLifecycle.published,
  languages: const [],
  photos: const [],
  startAt: DateTime.utc(2026, 12, 10, 3),
  endAt: endAt ?? DateTime.utc(2026, 12, 10, 5),
  cityName: 'Almaty',
  location: const EventMapPoint(
    address: 'Dostyk 1',
    latitude: 43.2,
    longitude: 76.9,
  ),
  meetingPoint: const EventMapPoint(
    address: 'Medeu gate',
    latitude: 43.1,
    longitude: 77,
  ),
  place: const EventCatalogPlace(name: 'Medeu'),
  eventType: type,
  audience: audience,
);

void main() {
  late _MockCalendar calendar;
  late AddEventToCalendarUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      CalendarEntry(
        title: '',
        startAt: DateTime(2026),
        endAt: DateTime(2026),
        link: '',
      ),
    );
  });

  setUp(() {
    calendar = _MockCalendar();
    useCase = AddEventToCalendarUseCase(calendar, 'https://example.test');
    when(() => calendar.add(any())).thenAnswer((_) async => const Right(true));
  });

  CalendarEntry captured() =>
      verify(() => calendar.add(captureAny())).captured.single as CalendarEntry;

  test(
    'a member gets the place, the Meeting Point and the event link',
    () async {
      final result = await useCase(
        AddEventToCalendarParams(
          event: _event(type: 'private'),
          languageCode: 'ru',
        ),
      );

      expect(result.getOrElse(() => false), isTrue);
      final entry = captured();
      expect(entry.title, 'Morning run');
      expect(entry.startAt, DateTime.utc(2026, 12, 10, 3));
      expect(entry.endAt, DateTime.utc(2026, 12, 10, 5));
      expect(entry.location, 'Medeu, Medeu gate');
      expect(entry.link, 'https://example.test/ru/e/e-1');
    },
  );

  test('a Private Event address is left out for a non-member', () async {
    await useCase(
      AddEventToCalendarParams(
        event: _event(type: 'private', audience: 'public'),
        languageCode: 'en',
      ),
    );

    expect(captured().location, 'Almaty');
  });
}
