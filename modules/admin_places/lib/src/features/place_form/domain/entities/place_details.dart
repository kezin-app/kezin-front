import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:equatable/equatable.dart';

/// A place as the server holds it, for the form (`AdminPlaceResponse`).
class PlaceDetails extends Equatable {
  const PlaceDetails({
    required this.placeId,
    required this.state,
    required this.draft,
    required this.notChecked90Days,
    required this.upcomingEventsCount,
    this.checkedAt,
  });

  final String placeId;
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

  @override
  List<Object?> get props => [
    placeId,
    state,
    draft,
    checkedAt,
    notChecked90Days,
    upcomingEventsCount,
  ];
}
