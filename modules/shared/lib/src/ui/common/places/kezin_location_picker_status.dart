/// Figma `Status` of `Product/Mobile/LocationPicker` and
/// `Product/Desktop/LocationPicker`.
enum KezinLocationPickerStatus {
  /// Searching: the field, the caller's results and the map.
  search,

  /// A place is chosen: its name and address, the map and an enabled
  /// Choose.
  selected,

  /// The catalog or the map failed: the error with Retry instead of the
  /// results and the map; the field stays usable (BRQ-04 A21).
  error,
}
