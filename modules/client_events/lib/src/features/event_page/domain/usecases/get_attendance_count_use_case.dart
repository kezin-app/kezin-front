import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Reads the Organizer's attendance counters for the event page (BRQ-06 S2
/// step 2, R8, AC15) through the `AttendanceCountReader` contract; the
/// attendance module implements it. A failure leaves the page without the
/// counters.
@lazySingleton
class GetAttendanceCountUseCase
    extends UseCase<AttendanceCount, EventIdParams> {
  GetAttendanceCountUseCase(this._reader);

  final AttendanceCountReader _reader;

  @override
  FutureEither<AttendanceCount> call(EventIdParams params) =>
      _reader.read(params.eventId);
}
