import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:equatable/equatable.dart';

/// Everything the place form opens with: the choices, the place when one is
/// edited, and what the signed-in role may do.
class PlaceFormData extends Equatable {
  const PlaceFormData({
    required this.catalog,
    required this.canEdit,
    this.place,
  });

  final PlaceCatalog catalog;

  /// Null when a new place is added.
  final PlaceDetails? place;

  /// False for Support, who reads the place only (BRQ-13 4.2).
  final bool canEdit;

  @override
  List<Object?> get props => [catalog, place, canEdit];
}
