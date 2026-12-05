/// The one description of an event's photos, read from the alt texts the
/// photos carry: the first that is not blank, trimmed, or empty when none
/// is (founder decision 2026-12-05: one optional description per event's
/// photos). Events saved before the decision may hold a different text per
/// photo; the first one wins.
String sharedPhotosAltText(Iterable<String?> altTexts) {
  for (final altText in altTexts) {
    final value = altText?.trim() ?? '';
    if (value.isNotEmpty) return value;
  }
  return '';
}
