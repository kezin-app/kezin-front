import 'package:add_2_calendar/add_2_calendar.dart' as plugin;
import 'package:client_events/src/features/event_page/domain/entities/calendar_entry.dart';
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: DeviceCalendar)
class Add2CalendarDeviceCalendar implements DeviceCalendar {
  const Add2CalendarDeviceCalendar();

  @override
  FutureEither<bool> add(CalendarEntry entry) => _guard(
    'add',
    () => plugin.Add2Calendar.addEvent2Cal(
      plugin.Event(
        title: entry.title,
        description: entry.link,
        location: entry.location,
        startDate: entry.startAt,
        endDate: entry.endAt,
        timeZone: 'Asia/Almaty',
        iosParams: plugin.IOSParams(url: entry.link),
      ),
    ),
  );

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
