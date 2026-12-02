import 'dart:async';

import 'package:client_events/src/features/event_page/domain/analytics/participation_events.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_save_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetEventSavedParams extends Equatable {
  const SetEventSavedParams(this.eventId, {required this.saved});

  final String eventId;

  /// True saves the event, false removes it from the saved ones.
  final bool saved;

  @override
  List<Object?> get props => [eventId, saved];
}

/// Saves an event, or removes it from the saved ones (BRQ-03 S1.4, A5;
/// Decision Q-SAVE). Returns the state the server holds. The Saved list itself
/// is built in Epic 107. A failure is tracked once.
@lazySingleton
class SetEventSavedUseCase extends UseCase<bool, SetEventSavedParams> {
  SetEventSavedUseCase(this._repository);

  final EventSaveRepository _repository;

  @override
  FutureEither<bool> call(SetEventSavedParams params) async {
    try {
      final result = await _repository.setSaved(
        params.eventId,
        saved: params.saved,
      );
      result.fold(
        (failure) => unawaited(
          Analytics.track(ParticipationUseCaseEvent.failure('save', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(ParticipationUseCaseEvent.failure('save', failure)),
      );
      return Left(failure);
    }
  }
}
