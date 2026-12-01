import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Address search (BRQ-04 S7.5): 3 or more characters; a shorter query
/// finds nothing and sends no request.
@lazySingleton
class SearchEventAddressesUseCase
    extends UseCase<List<AddressSuggestion>, String> {
  SearchEventAddressesUseCase(this._repository);

  static const minQueryLength = 3;

  final EventPlaceRepository _repository;

  @override
  FutureEither<List<AddressSuggestion>> call(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) return const Right([]);
    return _repository.searchAddresses(trimmed);
  }
}
