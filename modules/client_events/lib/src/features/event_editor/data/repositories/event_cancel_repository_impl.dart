import 'package:client_events/src/features/event_editor/data/api/event_cancel/kezin_event_cancel_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_cancel_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_cancel_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_cancel_reason_required_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_not_cancellable_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_cancel_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventCancelRepository)
class EventCancelRepositoryImpl implements EventCancelRepository {
  EventCancelRepositoryImpl(this._remote);

  final EventCancelRemoteDataSource _remote;

  @override
  FutureEither<EventCancelResult> cancel(
    String eventId, {
    required CancelReason reason,
    String? text,
  }) async {
    try {
      final response = await _remote.cancel(
        eventId,
        EventCancelRequest(reasonCode: reason.wire, reasonText: text),
      );
      return Right(
        EventCancelResult(countedInReputation: response.countedInReputation),
      );
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.cancel');
        final details = failure.details;
        if (failure is BackendFailure && details != null) {
          return Left(switch (details.errorCode) {
            'EVENT_NOT_CANCELLABLE' => EventNotCancellableFailure(
              source: failure.source,
              details: details,
            ),
            'EVENT_CANCEL_REASON_REQUIRED' => EventCancelReasonRequiredFailure(
              source: failure.source,
              details: details,
            ),
            _ => failure,
          });
        }
        return Left(failure);
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.cancel'));
    }
  }
}
