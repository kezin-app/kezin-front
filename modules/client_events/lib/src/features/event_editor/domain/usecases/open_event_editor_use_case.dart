import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_start.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_author_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class OpenEventEditorParams extends Equatable {
  const OpenEventEditorParams({
    required this.ownerId,
    required this.languageCode,
    this.placeId,
    this.editEventId,
    this.duplicateOf,
    this.now,
  });

  final String ownerId;

  /// The app UI language: the categories come in it and a new event speaks
  /// it (R17).
  final String languageCode;

  /// The catalog place of "Create an event here".
  final String? placeId;

  /// The published event to edit (S2).
  final String? editEventId;

  /// The own event whose copy opens as the new Draft (S6).
  final String? duplicateOf;

  /// The instant the rules are measured against; the clock by default.
  final DateTime? now;

  @override
  List<Object?> get props => [
    ownerId,
    languageCode,
    placeId,
    editEventId,
    duplicateOf,
    now,
  ];
}

/// Opens the editor (BRQ-04 S1, S2, S6).
///
/// A new event starts with the app language as its language (R17, AC23), no
/// type (R21, AC27) and, for "Create an event here", the place; a Draft kept
/// on the device is offered first (A18, AC22). Editing reads the event; a
/// duplicate is the event without its dates, with its own idempotency key,
/// and replaces the Draft on the device (AC14). Only an event that cannot be
/// read fails: the catalog and the Organizer row are optional.
@lazySingleton
class OpenEventEditorUseCase
    extends UseCase<EventEditorStart, OpenEventEditorParams> {
  OpenEventEditorUseCase(
    this._drafts,
    this._catalogs,
    this._places,
    this._edits,
    this._authors,
  );

  final EventDraftRepository _drafts;
  final CatalogRepository _catalogs;
  final EventPlaceRepository _places;
  final EventEditRepository _edits;
  final EventAuthorRepository _authors;

  @override
  FutureEither<EventEditorStart> call(OpenEventEditorParams params) async {
    final now = params.now ?? DateTime.now().toUtc();
    final eventId = params.editEventId ?? params.duplicateOf;
    EventEditSnapshot? snapshot;
    if (eventId != null) {
      final loaded = await _edits.load(eventId);
      snapshot = loaded.fold((_) => null, (value) => value);
      if (snapshot == null) {
        return Left(
          loaded.swap().getOrElse(() => UnknownFailure(source: '$runtimeType')),
        );
      }
    }

    final categories = await _catalogs.categories(
      languageCode: params.languageCode,
    );
    final author = (await _authors.read(
      params.ownerId,
    )).fold<EventOrganizerInfo?>((_) => null, (info) => info);
    final items = categories.fold(
      (_) => const <CatalogCategory>[],
      (items) => items,
    );
    final offline = categories.fold(
      (failure) => failure is NoConnectionFailure,
      (_) => false,
    );

    if (snapshot != null && params.editEventId != null) {
      return Right(
        EventEditorStart(
          draft: snapshot.draft,
          review: EventDraftRules.review(
            snapshot.draft,
            now: now,
            joinedCount: snapshot.joinedCount,
            original: snapshot.draft,
          ),
          categories: items,
          categoriesFailed: categories.isLeft(),
          offline: offline,
          author: author,
          cityId: snapshot.cityId,
          joinedCount: snapshot.joinedCount,
        ),
      );
    }

    if (snapshot != null) {
      final copy = EventDraftRules.normalize(
        snapshot.draft.copyWith(
          clientDraftId: newClientDraftId(),
          startAt: null,
          endAt: null,
          savedAt: now,
        ),
      );
      await _drafts.write(params.ownerId, copy);
      return Right(
        EventEditorStart(
          draft: copy,
          review: EventDraftRules.review(copy, now: now),
          categories: items,
          categoriesFailed: categories.isLeft(),
          offline: offline,
          author: author,
        ),
      );
    }

    final kept = (await _drafts.read(
      params.ownerId,
    )).fold<EventDraft?>((_) => null, (draft) => draft);
    final placeId = params.placeId;
    final location = placeId == null
        ? null
        : (await _places.getPlace(placeId)).fold<DraftLocation?>(
            (_) => null,
            (details) => DraftLocation(
              address: details.summary.addressText,
              placeId: details.summary.id,
              placeName: details.summary.name,
              latitude: details.summary.latitude,
              longitude: details.summary.longitude,
            ),
          );
    final fresh = EventDraftRules.fresh(
      languageCode: params.languageCode,
      location: location,
    );
    return Right(
      EventEditorStart(
        draft: fresh,
        review: EventDraftRules.review(fresh, now: now),
        keptDraft: kept,
        categories: items,
        categoriesFailed: categories.isLeft(),
        offline: offline,
        author: author,
      ),
    );
  }
}
