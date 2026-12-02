import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Confirms attendance ("I'm coming", BRQ-05 S4 steps 1-2, R7) inside the
/// window of 24 h before the start; a confirmation the Organizer reset (A8)
/// is confirmed again the same way. A success is counted as the anonymous
/// confirm counter (BRQ-14 S4).
@lazySingleton
class ConfirmAttendanceUseCase
    extends TrackedParticipationUseCase<MyParticipation, EventIdParams> {
  ConfirmAttendanceUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'confirm';

  @override
  FutureEither<MyParticipation> execute(EventIdParams params) async {
    final result = await _repository.confirmAttendance(params.eventId);
    result.fold(
      (_) {},
      (_) => unawaited(
        Analytics.track(ProductAnalyticsEvent(ProductAnalyticsName.confirm)),
      ),
    );
    return result;
  }
}
