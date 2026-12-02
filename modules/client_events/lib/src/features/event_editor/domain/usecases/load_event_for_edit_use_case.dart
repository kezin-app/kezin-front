import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class LoadEventForEditParams extends Equatable {
  const LoadEventForEditParams({
    required this.eventId,
    required this.languageCode,
  });

  final String eventId;
  final String languageCode;

  @override
  List<Object?> get props => [eventId, languageCode];
}

/// The event to edit and the categories to choose from (BRQ-04 S2). A
/// category list that cannot be loaded comes back empty; the event's own
/// category stays chosen.
class EventEditStart extends Equatable {
  const EventEditStart({
    required this.snapshot,
    this.categories = const [],
    this.categoriesFailed = false,
  });

  final EventEditSnapshot snapshot;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;

  @override
  List<Object?> get props => [snapshot, categories, categoriesFailed];
}

@lazySingleton
class LoadEventForEditUseCase
    extends UseCase<EventEditStart, LoadEventForEditParams> {
  LoadEventForEditUseCase(this._edits, this._catalogs);

  final EventEditRepository _edits;
  final CatalogRepository _catalogs;

  @override
  FutureEither<EventEditStart> call(LoadEventForEditParams params) async {
    final loaded = await _edits.load(params.eventId);
    final snapshot = loaded.fold<EventEditSnapshot?>((_) => null, (s) => s);
    if (snapshot == null) {
      return Left(
        loaded.swap().getOrElse(() => UnknownFailure(source: '$runtimeType')),
      );
    }
    final categories = await _catalogs.categories(
      languageCode: params.languageCode,
    );
    return Right(
      categories.fold(
        (_) => EventEditStart(snapshot: snapshot, categoriesFailed: true),
        (items) => EventEditStart(snapshot: snapshot, categories: items),
      ),
    );
  }
}
