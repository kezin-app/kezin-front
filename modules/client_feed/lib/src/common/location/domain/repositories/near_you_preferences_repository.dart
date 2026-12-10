import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What "near you" remembers on the device: that the explanation was shown
/// and the district the person chose (BRQ-03 S6, R8). Never a position.
abstract interface class NearYouPreferencesRepository {
  FutureEither<bool> wasExplained();

  FutureEither<Unit> markExplained();

  /// The district chosen before, with the name it had when chosen.
  FutureEither<NearYouDistrict?> readDistrict();

  FutureEither<Unit> saveDistrict(NearYouDistrict district);
}
