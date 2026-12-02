import 'package:client_events/src/features/event_editor/data/api/event_publish/kezin_event_publish_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_publish_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/mappers/event_create_request_mapper.dart';
import 'package:client_events/src/features/event_editor/data/mappers/event_publish_failure_mapper.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_publish_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventPublishRepository)
class EventPublishRepositoryImpl implements EventPublishRepository {
  EventPublishRepositoryImpl(this._remote);

  final EventPublishRemoteDataSource _remote;

  @override
  FutureEither<PublishResult> create(
    EventDraft draft, {
    required String cityId,
  }) async {
    try {
      final response = await _remote.create(
        draft.toCreateRequest(cityId: cityId),
      );
      return Right(
        PublishResult(
          eventId: response.event.eventId,
          underReview: response.outcome == 'under_review',
          warnings: [
            for (final warning in response.warnings ?? <EventWarning>[])
              ?warning.message,
          ],
        ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(source: '$runtimeType.create');
        return Left(failure.toPublishFailure());
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.create'));
    }
  }
}
