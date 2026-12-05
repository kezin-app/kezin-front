import 'package:add_2_calendar/add_2_calendar.dart' as plugin;
import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: DeviceCalendar)
class Add2CalendarDeviceCalendar implements DeviceCalendar {
  const Add2CalendarDeviceCalendar();

  @override
  Future<bool> add(CalendarEntry entry) => plugin.Add2Calendar.addEvent2Cal(
    plugin.Event(
      title: entry.title,
      description: entry.link,
      location: entry.location,
      startDate: entry.startAt,
      endDate: entry.endAt,
      timeZone: 'Asia/Almaty',
      iosParams: plugin.IOSParams(url: entry.link),
    ),
  );
}
