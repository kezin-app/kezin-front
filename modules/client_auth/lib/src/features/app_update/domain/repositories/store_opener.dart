/// Opens the app's store page (BRQ-01 S9, A24).
abstract interface class StoreOpener {
  /// Whether the store page was opened; false when nothing could open it.
  Future<bool> open(Uri url);
}
