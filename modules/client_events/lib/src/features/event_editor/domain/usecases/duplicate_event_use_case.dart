import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/load_event_for_edit_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class DuplicateEventParams extends Equatable {
  const DuplicateEventParams({
    required this.ownerId,
    required this.eventId,
    required this.languageCode,
  });

  final String ownerId;
  final String eventId;
  final String languageCode;

  @override
  List<Object?> get props => [ownerId, eventId, languageCode];
}

/// A new Draft with the values of an own event (BRQ-04 S6, AC14, FR-047):
/// everything but the dates; participants, chat and records are not part of
/// a Draft. It gets its own idempotency key and replaces the Draft on the
/// device, so the copy is what opens. The dates stay empty and must be set
/// before publishing.
@lazySingleton
class DuplicateEventUseCase
    extends UseCase<EventEditStart, DuplicateEventParams> {
  DuplicateEventUseCase(this._edits, this._catalogs, this._drafts);

  final EventEditRepository _edits;
  final CatalogRepository _catalogs;
  final EventDraftRepository _drafts;

  @override
  FutureEither<EventEditStart> call(DuplicateEventParams params) async {
    final loaded = await _edits.load(params.eventId);
    final snapshot = loaded.fold((_) => null, (value) => value);
    if (snapshot == null) {
      return Left(
        loaded.swap().getOrElse(() => UnknownFailure(source: '$runtimeType')),
      );
    }
    final copy = EventDraftRules.normalize(
      snapshot.draft.copyWith(
        clientDraftId: newClientDraftId(),
        startAt: null,
        endAt: null,
      ),
    );
    try {
      await _drafts.write(params.ownerId, copy);
    } on Object {
      // The copy is still shown; the next edit keeps it.
    }
    final categories = await _catalogs.categories(
      languageCode: params.languageCode,
    );
    final start = EventEditStart(
      snapshot: snapshot.copyWith(draft: copy),
      categories: categories.fold((_) => const [], (items) => items),
      categoriesFailed: categories.isLeft(),
    );
    return Right(start);
  }
}
