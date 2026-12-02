import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class UpdateEventDraftParams extends Equatable {
  const UpdateEventDraftParams({required this.ownerId, required this.draft});

  final String ownerId;
  final EventDraft draft;

  @override
  List<Object?> get props => [ownerId, draft];
}

/// Applies the Draft rules (A5) and keeps the result on the device (BRQ-04
/// S1.3). A Draft with nothing in it is not kept. Any input is kept, valid
/// or not (A2). A write that fails does not fail the edit: the form stays
/// usable and the next change saves again; the answer is the normalized
/// Draft either way.
@lazySingleton
class UpdateEventDraftUseCase
    extends UseCase<EventDraft, UpdateEventDraftParams> {
  UpdateEventDraftUseCase(this._repository);

  final EventDraftRepository _repository;

  @override
  FutureEither<EventDraft> call(UpdateEventDraftParams params) async {
    final normalized = EventDraftRules.normalize(params.draft);
    final draft = normalized.isBlank || normalized.clientDraftId != null
        ? normalized
        : normalized.copyWith(clientDraftId: newClientDraftId());
    try {
      if (draft.isBlank) {
        await _repository.clear(params.ownerId);
      } else {
        await _repository.write(params.ownerId, draft);
      }
    } on Object {
      // The repository must not throw; the edit goes on regardless.
    }
    return Right(draft);
  }
}
