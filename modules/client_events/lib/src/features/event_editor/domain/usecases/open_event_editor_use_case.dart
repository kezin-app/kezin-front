import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class OpenEventEditorParams extends Equatable {
  const OpenEventEditorParams({
    required this.ownerId,
    required this.languageCode,
  });

  final String ownerId;
  final String languageCode;

  @override
  List<Object?> get props => [ownerId, languageCode];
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
  });

  final EventDraft? draft;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;

  @override
  List<Object?> get props => [draft, categories, categoriesFailed];
}

@lazySingleton
class OpenEventEditorUseCase
    extends UseCase<EventEditorStart, OpenEventEditorParams> {
  OpenEventEditorUseCase(this._drafts, this._catalogs);

  final EventDraftRepository _drafts;
  final CatalogRepository _catalogs;

  @override
  FutureEither<EventEditorStart> call(OpenEventEditorParams params) async {
    final draft = (await _drafts.read(
      params.ownerId,
    )).fold<EventDraft?>((_) => null, (draft) => draft);
    final categories = await _catalogs.categories(
      languageCode: params.languageCode,
    );
    return Right(
      categories.fold(
        (_) => EventEditorStart(draft: draft, categoriesFailed: true),
        (items) => EventEditorStart(draft: draft, categories: items),
      ),
    );
  }
}
