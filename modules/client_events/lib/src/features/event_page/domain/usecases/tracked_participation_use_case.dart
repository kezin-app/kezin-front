import 'dart:async';

import 'package:client_events/src/features/event_page/domain/analytics/participation_events.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:core/core.dart';

/// A participation use case: [execute] does the work; this class returns its
/// result and tracks a failure once (an expected refusal such as a full event
/// is an answer, not a failure).
abstract class TrackedParticipationUseCase<T, Params>
    extends UseCase<T, Params> {
  /// The operation name of the failure event, for example `join`.
  String get operation;

  FutureEither<T> execute(Params params);

  @override
  FutureEither<T> call(Params params) async {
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
  }
}
