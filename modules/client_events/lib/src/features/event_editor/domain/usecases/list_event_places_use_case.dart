import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListEventPlacesParams extends Equatable {
  const ListEventPlacesParams({
    this.query = '',
    this.categoryId,
    this.startAt,
    this.endAt,
  });

  final String query;
  final String? categoryId;
  final DateTime? startAt;
  final DateTime? endAt;

  static const minQueryLength = 2;

  /// The query is long enough to search by name (D-13).
  bool get isSearch => query.trim().length >= minQueryLength;

  @override
  List<Object?> get props => [query, categoryId, startAt, endAt];
}

/// The popular places for the picker (BRQ-04 S7.1): all of them, or those
/// whose name matches a query of 2 or more characters (D-13); a shorter
/// query lists all places.
@lazySingleton
class ListEventPlacesUseCase
    extends UseCase<List<PlaceSummary>, ListEventPlacesParams> {
  ListEventPlacesUseCase(this._repository);

  final EventPlaceRepository _repository;

  @override
  FutureEither<List<PlaceSummary>> call(ListEventPlacesParams params) =>
      _repository.listPlaces(
        query: params.isSearch ? params.query.trim() : null,
        categoryId: params.categoryId,
        startAt: params.startAt,
        endAt: params.endAt,
      );
}
