import 'package:client_events/src/common/config/constants/client_events_names.dart';
import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Add to calendar" (BRQ-08 S3, R5, R6, A8): builds the entry with title,
/// start, end, the place allowed for the viewer and the event link, and opens
/// the OS calendar dialog. The place is the Meeting Point, otherwise the
/// Event Location, after the catalog place name; a Private Event address
/// goes in only for a member (R5), anyone else gets the city. Nothing is sent
/// to the servers of the app (R6). Returns whether the entry was saved; an
/// event without a start or end adds nothing; a calendar that cannot open is
/// a failure.
@lazySingleton
class AddEventToCalendarUseCase
    extends UseCase<bool, AddEventToCalendarParams> {
  AddEventToCalendarUseCase(
    this._calendar,
    @Named(publicWebUrlName) this._publicWebUrl,
  );

  final DeviceCalendar _calendar;
  final String _publicWebUrl;

  @override
  FutureEither<bool> call(AddEventToCalendarParams params) async {
    final event = params.event;
    final start = event.startAt;
    final end = event.endAt;
    if (start == null || end == null) return const Right(false);
    final entry = CalendarEntry(
      title: event.title,
      startAt: start,
      endAt: end,
      location: _location(event),
      link: '$_publicWebUrl/${params.languageCode}/e/${event.eventId}',
    );
    return _calendar.add(entry);
  }

  static String? _location(EventPageDetail event) {
    final private = event.eventType == 'private';
    if (private && !event.isMemberView) return event.cityName;
    final address = (event.meetingPoint ?? event.location)?.address;
    final parts = [
      event.place?.name,
      address ?? event.cityName,
    ].whereType<String>().where((part) => part.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(', ');
  }
}
