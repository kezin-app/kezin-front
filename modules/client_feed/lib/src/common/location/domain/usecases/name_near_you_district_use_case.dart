import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart';
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class NameNearYouDistrictParams extends Equatable {
  const NameNearYouDistrictParams({
    required this.district,
    required this.cityId,
    required this.languageCode,
  });

  final NearYouDistrict district;
  final String cityId;
  final String languageCode;

  @override
  List<Object?> get props => [district, cityId, languageCode];
}

/// The chosen district named in another interface language (BRQ-14 AC2), kept
/// on the device under that name. A district the city does not list keeps the
/// name it has.
@lazySingleton
class NameNearYouDistrictUseCase
    extends UseCase<NearYouDistrict, NameNearYouDistrictParams> {
  NameNearYouDistrictUseCase(this._districts, this._preferences);

  final DistrictsRepository _districts;
  final NearYouPreferencesRepository _preferences;

  @override
  FutureEither<NearYouDistrict> call(NameNearYouDistrictParams params) async {
    final listed = await _districts.list(
      cityId: params.cityId,
      languageCode: params.languageCode,
    );
    return listed.fold((failure) => Future.value(Left(failure)), (
      districts,
    ) async {
      final named = districts.firstWhere(
        (district) => district.id == params.district.id,
        orElse: () => params.district,
      );
      // Not remembered only means the old name returns at the next start.
      if (named != params.district) await _preferences.saveDistrict(named);
      return Right(named);
    });
  }
}
