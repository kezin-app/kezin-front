import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_change.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ChangeEventDraftParams extends Equatable {
  const ChangeEventDraftParams({
    required this.ownerId,
    required this.draft,
    this.original,
    this.joinedCount = 0,
    this.now,
  });

  final String ownerId;
  final EventDraft draft;

  /// Editing a published event: its values when the editor opened. Such a
  /// change never touches the Draft on the device.
  final EventDraft? original;
  final int joinedCount;

  /// The instant the rules are measured against; the clock by default.
  final DateTime? now;

  @override
  List<Object?> get props => [ownerId, draft, original, joinedCount, now];
}

/// Applies the rules to a changed Draft (A5), says what they make of it
/// (R20, A3, A9, S5.4) and, for a new event, keeps it on the device (BRQ-04
/// S1.3, R12). A Draft with nothing in it is not kept. Any input is kept,
/// valid or not (A2). A write that fails does not fail the change: the
/// editor stays usable and the next change saves again.
@lazySingleton
class ChangeEventDraftUseCase
    extends UseCase<EventDraftChange, ChangeEventDraftParams> {
  ChangeEventDraftUseCase(this._repository);

  final EventDraftRepository _repository;

  @override
  FutureEither<EventDraftChange> call(ChangeEventDraftParams params) async {
    final now = params.now ?? DateTime.now().toUtc();
    final normalized = EventDraftRules.normalize(params.draft);
    final original = params.original;
    if (original != null) {
      return Right(
        EventDraftChange(
          draft: normalized,
          review: EventDraftRules.review(
            normalized,
            now: now,
            joinedCount: params.joinedCount,
            original: original,
          ),
        ),
      );
    }
    final draft = normalized.isBlank
        ? normalized
        : normalized.copyWith(
            clientDraftId: normalized.clientDraftId ?? newClientDraftId(),
            savedAt: now,
          );
    if (draft.isBlank) {
      await _repository.clear(params.ownerId);
    } else {
      await _repository.write(params.ownerId, draft);
    }
    return Right(
      EventDraftChange(
        draft: draft,
        review: EventDraftRules.review(draft, now: now),
      ),
    );
  }
}
