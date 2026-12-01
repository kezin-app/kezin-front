import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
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
  });

  final String ownerId;
  final String languageCode;

  /// The catalog place of "Create an event here" (Story 103.7).
  final String? placeId;

  @override
  List<Object?> get props => [ownerId, languageCode, placeId];
}

/// What the form needs when it opens: the kept Draft, if any (BRQ-04 S1.1,
/// A18, AC22), and the categories to choose from. A Draft that cannot be
/// read is treated as none; categories that cannot be loaded come back
/// empty with [EventEditorStart.categoriesFailed] set, so the rest of the
/// form still works (the Draft is never lost for a catalog failure).
class EventEditorStart extends Equatable {
  const EventEditorStart({
    this.draft,
    this.categories = const [],
    this.categoriesFailed = false,
    this.placeLocation,
  });

  final EventDraft? draft;

  /// The place the event starts at, when the entry came from a place and
  /// the place could be read; used only for an empty form.
  final DraftLocation? placeLocation;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;

  @override
  List<Object?> get props => [
    draft,
    categories,
    categoriesFailed,
    placeLocation,
  ];
}

@lazySingleton
class OpenEventEditorUseCase
    extends UseCase<EventEditorStart, OpenEventEditorParams> {
  OpenEventEditorUseCase(this._drafts, this._catalogs, this._places);

  final EventDraftRepository _drafts;
  final CatalogRepository _catalogs;
  final EventPlaceRepository _places;

  @override
  FutureEither<EventEditorStart> call(OpenEventEditorParams params) async {
    final draft = (await _drafts.read(
      params.ownerId,
    )).fold<EventDraft?>((_) => null, (draft) => draft);
    final categories = await _catalogs.categories(
      languageCode: params.languageCode,
    );
    final placeId = params.placeId;
    final placeLocation = placeId == null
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
    return Right(
      categories.fold(
        (_) => EventEditorStart(
          draft: draft,
          categoriesFailed: true,
          placeLocation: placeLocation,
        ),
        (items) => EventEditorStart(
          draft: draft,
          categories: items,
          placeLocation: placeLocation,
        ),
      ),
    );
  }
}
