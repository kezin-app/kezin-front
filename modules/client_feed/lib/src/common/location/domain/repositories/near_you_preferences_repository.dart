/// What "near you" remembers on the device: that the explanation was shown
/// and the district the person chose (BRQ-03 S6, R8). Never a position.
abstract interface class NearYouPreferencesRepository {
  Future<bool> wasExplained();

  Future<void> markExplained();

  Future<String?> readDistrictId();

  Future<void> saveDistrictId(String districtId);
}
