import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Leaves the waitlist (BRQ-05 4.6 waiting to left); the positions behind
/// move up.
@lazySingleton
class LeaveWaitlistUseCase
    extends TrackedParticipationUseCase<MyParticipation, EventIdParams> {
  LeaveWaitlistUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'leave_waitlist';

  @override
  FutureEither<MyParticipation> execute(EventIdParams params) =>
      _repository.leaveWaitlist(params.eventId);
}
