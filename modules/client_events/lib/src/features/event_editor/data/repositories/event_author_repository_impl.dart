import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_author_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_author_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventAuthorRepository)
class EventAuthorRepositoryImpl implements EventAuthorRepository {
  EventAuthorRepositoryImpl(this._remote);

  final EventAuthorRemoteDataSource _remote;

  @override
  FutureEither<EventOrganizerInfo> read(String userId) async {
    try {
      final profile = await _remote.getProfile(userId);
      final avatar = profile.avatar;
      return Right(
        EventOrganizerInfo(
          userId: userId,
          name: profile.displayName,
          avatar: avatar == null
              ? null
              : EventImage(url: avatar.url, altText: avatar.altText),
          isCommercial: profile.isCommercial ?? false,
          eventsCreated: profile.stats.eventsCreated,
          eventsAttended: profile.stats.eventsAttended,
          attendanceRatePercent:
              profile.stats.reputation?.attendanceRatePercent,
        ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.read'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.read'));
    }
  }
}
