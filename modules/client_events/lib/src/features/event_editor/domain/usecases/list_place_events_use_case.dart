import 'package:client_events/src/features/event_editor/domain/entities/place_events_page.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListPlaceEventsParams extends Equatable {
  const ListPlaceEventsParams(this.placeId, {this.page = 1});

  final String placeId;
  final int page;

  @override
  List<Object?> get props => [placeId, page];
}

/// The upcoming events at a place, nearest start first (BRQ-04 R24).
@lazySingleton
class ListPlaceEventsUseCase
    extends UseCase<PlaceEventsPage, ListPlaceEventsParams> {
  ListPlaceEventsUseCase(this._repository);

  final EventPlaceRepository _repository;

  @override
  FutureEither<PlaceEventsPage> call(ListPlaceEventsParams params) =>
      _repository.listPlaceEvents(params.placeId, page: params.page);
}
