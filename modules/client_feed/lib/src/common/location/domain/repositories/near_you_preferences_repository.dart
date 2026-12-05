import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What "near you" remembers on the device: that the explanation was shown
/// and the district the person chose (BRQ-03 S6, R8). Never a position.
abstract interface class NearYouPreferencesRepository {
  FutureEither<bool> wasExplained();

  FutureEither<Unit> markExplained();

  FutureEither<String?> readDistrictId();

  FutureEither<Unit> saveDistrictId(String districtId);
}
