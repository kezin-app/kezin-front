/// A row that a `KezinListGroup` insets its divider for: rows with a
/// leading tile start their text after it, so the divider above them does
/// too.
///
/// `KezinSettingsRow` and `KezinListAction` implement it; a widget that
/// wraps one of them in a group (for example a swipeable row) implements
/// it as well and forwards [hasLeading].
abstract interface class KezinGroupedRow {
  /// Whether the row shows its `Leading` slot.
  bool get hasLeading;
}
