import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:equatable/equatable.dart';

/// One place of the catalog as the list shows it (BRQ-13 S6 steps 1-2).
class Place extends Equatable {
  const Place({
    required this.placeId,
    required this.name,
    required this.kind,
    required this.subtype,
    required this.state,
    required this.notChecked90Days,
    required this.updatedAt,
    this.district,
    this.checkedAt,
  });

  final String placeId;

  /// Localized by the server for the interface language.
  final String name;
  final PlaceKind kind;
  final PlaceSubtype subtype;
  final String? district;
  final PlaceState state;

  /// The calendar date (`YYYY-MM-DD`) the hours or the access information
  /// was last confirmed, or null when it never was.
  final String? checkedAt;

  /// Whether the confirmation is missing or older than 90 days. The server
  /// works it out; the client never counts it (D-13).
  final bool notChecked90Days;
  final DateTime updatedAt;

  bool get isArchived => state == PlaceState.archived;

  @override
  List<Object?> get props => [
    placeId,
    name,
    kind,
    subtype,
    district,
    state,
    checkedAt,
    notChecked90Days,
    updatedAt,
  ];
}

/// The keys the list sorts by (`sort_key`).
enum PlaceSortKey {
  name('name'),
  checkedAt('checked_at'),
  updatedAt('updated_at');

  const PlaceSortKey(this.value);

  /// What the contract names the key.
  final String value;
}

/// What the list asks for: one page, sorted and filtered.
class PlaceListQuery extends Equatable {
  const PlaceListQuery({
    this.page = 1,
    this.sortKey = PlaceSortKey.name,
    this.ascending = true,
    this.state,
    this.notChecked90DaysOnly = false,
  });

  /// 1-based.
  final int page;
  final PlaceSortKey sortKey;
  final bool ascending;

  /// Narrows the list to active or archived places; null shows both.
  final PlaceState? state;

  /// Shows only the places the server flags as not confirmed for 90 days.
  final bool notChecked90DaysOnly;

  PlaceListQuery copyWith({
    int? page,
    PlaceSortKey? sortKey,
    bool? ascending,
    PlaceState? state,
    bool clearState = false,
    bool? notChecked90DaysOnly,
  }) => PlaceListQuery(
    page: page ?? this.page,
    sortKey: sortKey ?? this.sortKey,
    ascending: ascending ?? this.ascending,
    state: clearState ? null : (state ?? this.state),
    notChecked90DaysOnly: notChecked90DaysOnly ?? this.notChecked90DaysOnly,
  );

  @override
  List<Object?> get props => [
    page,
    sortKey,
    ascending,
    state,
    notChecked90DaysOnly,
  ];
}

/// One page of places, with what the signed-in role may do.
class PlacePage extends Equatable {
  const PlacePage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canManage = false,
  });

  final List<Place> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// False for Support, who reads the catalog only (BRQ-13 4.2).
  final bool canManage;

  PlacePage withCanManage({required bool canManage}) => PlacePage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canManage: canManage,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canManage];
}

/// Archives a place or returns an archived one to the picker, with the
/// reason the server logs (BRQ-13 S6 step 3).
class PlaceStateChange extends Equatable {
  const PlaceStateChange({
    required this.placeId,
    required this.target,
    required this.reason,
  });

  final String placeId;

  /// The state the place is moved to.
  final PlaceState target;
  final String reason;

  @override
  List<Object?> get props => [placeId, target, reason];
}
