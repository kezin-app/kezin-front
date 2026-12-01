import 'dart:async';

import 'package:client_events/src/features/event_page/domain/analytics/participation_events.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// A participation use case: [execute] does the work; this class returns its
/// result, tracks a failure once (an expected refusal such as a full event is
/// an answer, not a failure) and turns a throw into an unknown failure.
abstract class TrackedParticipationUseCase<T, Params>
    extends UseCase<T, Params> {
  /// The operation name of the failure event, for example `join`.
  String get operation;

  FutureEither<T> execute(Params params);

  @override
  FutureEither<T> call(Params params) async {
    try {
      final result = await execute(params);
      result.fold((failure) {
        if (failure is! ParticipationFailure) {
          unawaited(
            Analytics.track(
              ParticipationUseCaseEvent.failure(operation, failure),
            ),
          );
        }
      }, (_) {});
      return result;
    } on Object {
      // A repository must not throw; if one does, the screen shows an error.
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(ParticipationUseCaseEvent.failure(operation, failure)),
      );
      return Left(failure);
    }
  }
}
