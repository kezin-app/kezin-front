import 'dart:async';

import 'package:client_events/src/features/event_page/domain/analytics/get_event_page_events.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_page_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetEventPageParams extends Equatable {
  const GetEventPageParams(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

/// Loads an event page (BRQ-01 AC2, AC14, A20; BRQ-03 A8). A failed load is
/// tracked once, without the event id or any event value; an unknown event
/// is an expected answer and is not tracked.
@lazySingleton
class GetEventPageUseCase extends UseCase<EventPageDetail, GetEventPageParams> {
  GetEventPageUseCase(this._repository);

  final EventPageRepository _repository;

  @override
  FutureEither<EventPageDetail> call(GetEventPageParams params) async {
    try {
      final result = await _repository.getEvent(params.eventId);
      result.fold((failure) {
        if (failure is! EventNotFoundFailure) {
          unawaited(Analytics.track(GetEventPageUseCaseEvent.failure(failure)));
        }
      }, (_) {});
      return result;
    } on Object {
      // A repository must not throw; if one does, the screen shows an error.
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(GetEventPageUseCaseEvent.failure(failure)));
      return Left(failure);
    }
  }
}
