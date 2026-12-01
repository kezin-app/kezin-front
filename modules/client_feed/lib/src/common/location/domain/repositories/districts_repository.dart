import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:core/core.dart';

/// The districts of a city (contract `catalogs_list_districts`).
abstract interface class DistrictsRepository {
  /// The active districts of [cityId], names in [languageCode].
  FutureEither<List<NearYouDistrict>> list({
    required String cityId,
    required String languageCode,
  });
}
