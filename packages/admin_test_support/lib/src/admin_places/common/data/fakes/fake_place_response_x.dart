import 'package:admin_api/admin_api.dart';

/// Copies of a generated place for the fake servers. The generated model has
/// no `copyWith`; the fakes change a few fields at a time.
extension FakePlaceResponseX on AdminPlaceResponse {
  AdminPlaceResponse copyWith({
    AdminPlaceState? state,
    String? checkedAt,
    bool? notChecked90Days,
    DateTime? archivedAt,
    bool clearArchivedAt = false,
    AdminPlaceStaffRef? updatedBy,
    DateTime? updatedAt,
  }) => AdminPlaceResponse(
    placeId: placeId,
    state: state ?? this.state,
    city: city,
    district: district,
    kind: kind,
    subtype: subtype,
    names: names,
    shortDescription: shortDescription,
    description: description,
    address: address,
    point: point,
    openingHours: openingHours,
    hoursExceptions: hoursExceptions,
    access: access,
    howToGet: howToGet,
    tips: tips,
    photos: photos,
    categories: categories,
    checkedAt: checkedAt ?? this.checkedAt,
    notChecked90Days: notChecked90Days ?? this.notChecked90Days,
    upcomingEventsCount: upcomingEventsCount,
    archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
    createdBy: createdBy,
    updatedBy: updatedBy ?? this.updatedBy,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
