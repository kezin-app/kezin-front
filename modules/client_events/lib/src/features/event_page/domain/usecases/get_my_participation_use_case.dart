import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class EventIdParams extends Equatable {
  const EventIdParams(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

/// Reads the signed-in viewer's own relation to an event (BRQ-05 S1-S4):
/// the effective join mode, the waitlist position, the confirmation window
/// and the late-withdrawal flag. Only for a signed-in viewer; a guest has no
/// participation and the page never calls it.
@lazySingleton
class GetMyParticipationUseCase
    extends TrackedParticipationUseCase<MyParticipation, EventIdParams> {
  GetMyParticipationUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'get';

  @override
  FutureEither<MyParticipation> execute(EventIdParams params) =>
      _repository.getMine(params.eventId);
}
