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
