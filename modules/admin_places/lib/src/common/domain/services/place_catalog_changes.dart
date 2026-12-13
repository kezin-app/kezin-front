import 'dart:async';

import 'package:injectable/injectable.dart';

/// Tells that a place of the catalog was added or saved, so the list reloads
/// however the form was opened: from the list, or by its own address.
@lazySingleton
class PlaceCatalogChanges {
  final _changes = StreamController<void>.broadcast();

  Stream<void> get stream => _changes.stream;

  void announce() => _changes.add(null);
}
