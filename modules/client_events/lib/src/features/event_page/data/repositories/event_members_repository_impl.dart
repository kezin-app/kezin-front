import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart'
    as api;
import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_members_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: EventMembersRepository)
class EventMembersRepositoryImpl implements EventMembersRepository {
  EventMembersRepositoryImpl(this._api);

  /// The contract's largest page.
  static const _pageSize = 100;

  final api.KezinParticipationApi _api;

  @override
  FutureEither<EventMemberPage> list(
    String eventId, {
    required int page,
  }) async {
    try {
      final response = await _api.participations.participationsListMembers(
        eventId: eventId,
        pageNumber: page,
        limit: _pageSize,
      );
      return Right(
        EventMemberPage(
          members: [
            for (final item in response.items)
              EventMember(
                userId: item.person.userId,
                name: item.person.displayName,
                isOrganizer: item.isOrganizer ?? false,
                avatar: item.person.avatar == null
                    ? null
                    : EventImage(
                        url: item.person.avatar?.url ?? '',
                        altText: item.person.avatar?.altText,
                      ),
                isDeleted: item.person.isDeleted ?? false,
              ),
          ],
          hasNext: response.pagination.hasNext,
        ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.list'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.list'));
    }
  }
}
