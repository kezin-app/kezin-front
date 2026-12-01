import 'dart:async';

import 'package:admin_events/src/features/events/domain/analytics/event_events.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Reads the staff card of one event (BRQ-13 S1 step 3, S3, A1): every
/// field staff may see, the review routing and the state history. All four
/// roles read it; a `403` or a missing event comes back as a failure.
@lazySingleton
class GetEventUseCase extends UseCase<StaffEvent, String> {
  GetEventUseCase(this._repository);

  final EventRepository _repository;

  @override
  FutureEither<StaffEvent> call(String eventId) async {
    final result = await _repository.get(eventId);
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => EventUseCaseEvent.failure(
            'get',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (event) => EventUseCaseEvent.success(
            'get',
            properties: {'state': event.state.name, 'kind': event.kind.name},
          ),
        ),
      ),
    );
    return result;
  }
}
