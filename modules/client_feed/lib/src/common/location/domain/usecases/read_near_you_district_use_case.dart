import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The district chosen before, null when none or unreadable.
@lazySingleton
class ReadNearYouDistrictUseCase extends UseCase<String?, NoParams> {
  ReadNearYouDistrictUseCase(this._preferences);

  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<String?> call(NoParams params) async {
    try {
      return Right(await _preferences.readDistrictId());
    } on Object {
      return const Right(null);
    }
  }
}
