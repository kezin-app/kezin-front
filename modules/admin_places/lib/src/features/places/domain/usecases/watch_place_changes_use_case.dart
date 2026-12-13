import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The additions and saves of places made while the list is open behind the
/// form (BRQ-13 S6 steps 1-2).
@lazySingleton
class WatchPlaceChangesUseCase implements StreamUseCase<Unit, NoParams> {
  WatchPlaceChangesUseCase(this._changes);

  final PlaceCatalogChanges _changes;

  @override
  StreamEither<Unit> connect(NoParams params) =>
      _changes.stream.map((_) => const Right(unit));

  @override
  Future<void> disconnect() async {
    // Nothing to release: cancelling the subscription is enough.
  }
}
