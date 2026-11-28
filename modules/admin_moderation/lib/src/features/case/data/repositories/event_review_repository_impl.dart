import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/event_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/event_review_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/event_review_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: EventReviewRepository)
class EventReviewRepositoryImpl implements EventReviewRepository {
  EventReviewRepositoryImpl(this._remoteDataSource);

  final EventReviewRemoteDataSource _remoteDataSource;

  @override
  FutureEither<EventReview> getReview(String eventId) async {
    final source = '$runtimeType.getReview';
    try {
      final response = await _remoteDataSource.getEventReview(eventId);
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
