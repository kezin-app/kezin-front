import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/mappers/event_mapper.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: EventRepository)
class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._remoteDataSource);

  final EventRemoteDataSource _remoteDataSource;

  @override
  FutureEither<EventSummaryPage> list({
    required int page,
    required EventFilter filter,
  }) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: EventRules.pageSize,
        sortKey: filter.sortKey.wire,
        sortingMethod: filter.ascending
            ? api.AdminUsersListAccountDeletionsSortingMethod.asc
            : api.AdminUsersListAccountDeletionsSortingMethod.desc,
        query: filter.query.isEmpty ? null : filter.query,
        organizerId: filter.organizerId.isEmpty ? null : filter.organizerId,
        state: filter.state?.toApi(),
        type: filter.kind?.toApi(),
        postReviewFlagged: filter.postReviewFlagged ? true : null,
        startFrom: filter.startFrom,
        startTo: filter.startTo,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<StaffEvent> get(String eventId) async {
    final source = '$runtimeType.get';
    try {
      return Right((await _remoteDataSource.get(eventId)).toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
