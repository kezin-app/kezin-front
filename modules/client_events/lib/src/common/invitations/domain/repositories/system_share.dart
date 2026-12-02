/// The OS share sheet (BRQ-07 S1): Kezin sends nothing itself, the person
/// picks the app.
abstract interface class SystemShare {
  Future<void> share({required String text, String? subject});
}
