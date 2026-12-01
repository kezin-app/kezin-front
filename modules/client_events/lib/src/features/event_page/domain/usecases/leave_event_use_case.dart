import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Leaves an event the viewer is going to (BRQ-05 S5): the seat is freed and
/// the next waiting person is offered it. A late withdrawal is recorded
/// privately by the server (R9).
@lazySingleton
class LeaveEventUseCase
    extends TrackedParticipationUseCase<MyParticipation, EventIdParams> {
  LeaveEventUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'leave';

  @override
  FutureEither<MyParticipation> execute(EventIdParams params) =>
      _repository.leave(params.eventId);
}
