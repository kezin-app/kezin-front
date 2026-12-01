import 'dart:async';

import 'package:client_feed/src/common/location/domain/analytics/near_you_events.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListNearYouDistrictsParams extends Equatable {
  const ListNearYouDistrictsParams({
    required this.cityId,
    required this.languageCode,
  });

  final String cityId;
  final String languageCode;

  @override
  List<Object?> get props => [cityId, languageCode];
}

/// The districts to choose from; a failure is tracked once.
@lazySingleton
class ListNearYouDistrictsUseCase
    extends UseCase<List<NearYouDistrict>, ListNearYouDistrictsParams> {
  ListNearYouDistrictsUseCase(this._districts);

  final DistrictsRepository _districts;

  @override
  FutureEither<List<NearYouDistrict>> call(
    ListNearYouDistrictsParams params,
  ) async {
    try {
      final result = await _districts.list(
        cityId: params.cityId,
        languageCode: params.languageCode,
      );
      result.fold(
        (failure) => unawaited(
          Analytics.track(NearYouUseCaseEvent.failure('districts', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(NearYouUseCaseEvent.failure('districts', failure)),
      );
      return Left(failure);
    }
  }
}
