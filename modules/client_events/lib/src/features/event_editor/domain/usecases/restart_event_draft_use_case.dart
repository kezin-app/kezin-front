import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_change.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class RestartEventDraftParams extends Equatable {
  const RestartEventDraftParams({
    required this.ownerId,
    required this.languageCode,
    this.location,
    this.now,
  });

  final String ownerId;
  final String languageCode;

  /// The place of "Create an event here", kept for the new event.
  final DraftLocation? location;
  final DateTime? now;

  @override
  List<Object?> get props => [ownerId, languageCode, location, now];
}

/// "New event" and "Start over": deletes the Draft kept on the device
/// (BRQ-04 S1.1, AC22, 4.6 Draft → Deleted) and answers a new event with its
/// defaults (R17, R21). A failure to clear is not shown; the next change
/// overwrites the old Draft anyway.
@lazySingleton
class RestartEventDraftUseCase
    extends UseCase<EventDraftChange, RestartEventDraftParams> {
  RestartEventDraftUseCase(this._repository);

  final EventDraftRepository _repository;

  @override
  FutureEither<EventDraftChange> call(RestartEventDraftParams params) async {
    await _repository.clear(params.ownerId);
    final draft = EventDraftRules.fresh(
      languageCode: params.languageCode,
      location: params.location,
    );
    return Right(
      EventDraftChange(
        draft: draft,
        review: EventDraftRules.review(
          draft,
          now: params.now ?? DateTime.now().toUtc(),
        ),
      ),
    );
  }
}
