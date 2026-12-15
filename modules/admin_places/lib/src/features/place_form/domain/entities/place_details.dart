import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:equatable/equatable.dart';

/// The version of a place a change starts from: the server takes a change
/// only while the place still has this `updated_at` (D-39).
class PlaceRevision extends Equatable {
  const PlaceRevision({required this.placeId, required this.updatedAt});

  final String placeId;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [placeId, updatedAt];
}

/// A place as the server holds it, for the form (`AdminPlaceResponse`).
class PlaceDetails extends Equatable {
  const PlaceDetails({
    required this.placeId,
    required this.updatedAt,
    required this.state,
    required this.draft,
    required this.notChecked90Days,
    required this.upcomingEventsCount,
    this.checkedAt,
  });

  final String placeId;

  /// When the place was last changed, exactly as the server sent it.
  final DateTime updatedAt;
  final PlaceState state;

  /// What the form edits.
  final PlaceDraft draft;

  /// The date (`YYYY-MM-DD`) the hours or access information was last
  /// confirmed, or null when it never was.
  final String? checkedAt;

  /// The server's 90-day flag (D-13).
  final bool notChecked90Days;
  final int upcomingEventsCount;

  bool get isArchived => state == PlaceState.archived;

  PlaceRevision get revision =>
      PlaceRevision(placeId: placeId, updatedAt: updatedAt);

  @override
  List<Object?> get props => [
    placeId,
    updatedAt,
    state,
    draft,
    checkedAt,
    notChecked90Days,
    upcomingEventsCount,
  ];
}
