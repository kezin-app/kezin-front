import 'package:client_events/src/features/event_organizer/domain/entities/roster_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The going participants and who confirmed (BRQ-05 S4 step 2).
@lazySingleton
class LoadRosterUseCase extends UseCase<List<RosterEntry>, String> {
  LoadRosterUseCase(this._repository);

  final EventRosterRepository _repository;

  @override
  FutureEither<List<RosterEntry>> call(String eventId) =>
      _repository.roster(eventId);
}
