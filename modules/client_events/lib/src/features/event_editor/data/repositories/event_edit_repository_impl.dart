import 'package:client_events/src/features/event_editor/data/datasources/event_edit_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/mappers/event_edit_failure_mapper.dart';
import 'package:client_events/src/features/event_editor/data/mappers/event_edit_mapper.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventEditRepository)
class EventEditRepositoryImpl implements EventEditRepository {
  EventEditRepositoryImpl(this._remote);

  final EventEditRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(failure.toEditFailure());
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }

  @override
  FutureEither<EventEditSnapshot> load(String eventId) =>
      _guard('load', () async => (await _remote.get(eventId)).toSnapshot());

  @override
  FutureEither<EventUpdateResult> update(
    String eventId,
    EventDraft draft, {
    required String? cityId,
  }) => _guard('update', () async {
    final response = await _remote.update(
      eventId,
      draft.toUpdateRequest(cityId: cityId),
    );
    return EventUpdateResult(
      hiddenPendingReview: response.outcome == 'hidden_pending_review',
      participantsNotified: response.participantsNotified ?? false,
    );
  });
}
