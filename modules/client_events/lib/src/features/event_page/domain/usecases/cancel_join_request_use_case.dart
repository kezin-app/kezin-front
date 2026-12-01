import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Cancels the viewer's pending join request (BRQ-05 S2 step 3, R15, AC15):
/// it moves to Completed with status Cancelled in My requests.
@lazySingleton
class CancelJoinRequestUseCase
    extends TrackedParticipationUseCase<MyParticipation, EventIdParams> {
  CancelJoinRequestUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'cancel_request';

  @override
  FutureEither<MyParticipation> execute(EventIdParams params) =>
      _repository.cancelJoinRequest(params.eventId);
}
