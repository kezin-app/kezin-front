import 'dart:async';

import 'package:client_events/src/features/event_page/domain/analytics/participation_events.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_members_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListEventMembersParams extends Equatable {
  const ListEventMembersParams(this.eventId, {this.page = 1});

  final String eventId;
  final int page;

  @override
  List<Object?> get props => [eventId, page];
}

/// Reads a page of the members of an event: the Organizer first, then every
/// participant, display name and avatar only (BRQ-05 S6, R11). Only for the
/// Organizer and joined participants; the server refuses anyone else. A
/// failure is tracked once.
@lazySingleton
class ListEventMembersUseCase
    extends UseCase<EventMemberPage, ListEventMembersParams> {
  ListEventMembersUseCase(this._repository);

  final EventMembersRepository _repository;

  @override
  FutureEither<EventMemberPage> call(ListEventMembersParams params) async {
    try {
      final result = await _repository.list(params.eventId, page: params.page);
      result.fold(
        (failure) => unawaited(
          Analytics.track(
            ParticipationUseCaseEvent.failure('members', failure),
          ),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(ParticipationUseCaseEvent.failure('members', failure)),
      );
      return Left(failure);
    }
  }
}
