import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetEventPlaceParams extends Equatable {
  const GetEventPlaceParams(this.placeId, {this.startAt, this.endAt});

  final String placeId;
  final DateTime? startAt;
  final DateTime? endAt;

  @override
  List<Object?> get props => [placeId, startAt, endAt];
}

/// One place with its hours for the event time (BRQ-04 S7.3, A19).
@lazySingleton
class GetEventPlaceUseCase extends UseCase<PlaceDetails, GetEventPlaceParams> {
  GetEventPlaceUseCase(this._repository);

  final EventPlaceRepository _repository;

  @override
  FutureEither<PlaceDetails> call(GetEventPlaceParams params) =>
      _repository.getPlace(
        params.placeId,
        startAt: params.startAt,
        endAt: params.endAt,
      );
}
