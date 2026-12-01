/// Whether a place is in the nature or is a venue (BRQ-04 4.7). A venue has
/// weekly opening hours; a nature place has access rules.
enum PlaceKind { nature, venue }

/// The subtype of a place (BRQ-04 4.7).
enum PlaceSubtype {
  mountain,
  trail,
  park,
  lake,
  cafe,
  anticafe,
  sportsHall,
  studio,
  other,
}

/// Whether a place is offered in the picker (active) or hidden from it
/// (archived). Events that already use an archived place keep its address
/// (BRQ-04 A20; D-13).
enum PlaceState { active, archived }

/// The subtypes a place of this kind can have (BRQ-04 4.7): the nature ones for
/// a nature place, the venue ones for a venue.
extension PlaceKindSubtypesX on PlaceKind {
  List<PlaceSubtype> get subtypes => switch (this) {
    PlaceKind.nature => const [
      PlaceSubtype.mountain,
      PlaceSubtype.trail,
      PlaceSubtype.park,
      PlaceSubtype.lake,
      PlaceSubtype.other,
    ],
    PlaceKind.venue => const [
      PlaceSubtype.cafe,
      PlaceSubtype.anticafe,
      PlaceSubtype.sportsHall,
      PlaceSubtype.studio,
      PlaceSubtype.other,
    ],
  };
}
