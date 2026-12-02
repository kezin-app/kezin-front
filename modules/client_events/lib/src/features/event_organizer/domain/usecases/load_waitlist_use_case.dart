import 'package:client_events/src/features/event_organizer/domain/entities/waitlist_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The waiting people in promotion order (BRQ-05 S3, A5, R4).
@lazySingleton
class LoadWaitlistUseCase extends UseCase<List<WaitlistEntry>, String> {
  LoadWaitlistUseCase(this._repository);

  final EventRosterRepository _repository;

  @override
  FutureEither<List<WaitlistEntry>> call(String eventId) =>
      _repository.waitlist(eventId);
}
