import 'package:equatable/equatable.dart';

/// A district of the city the person can choose when location is not
/// available (contract `CatalogDistrict`).
class NearYouDistrict extends Equatable {
  const NearYouDistrict({required this.id, required this.name});

  final String id;

  /// Localized for the requested language.
  final String name;

  @override
  List<Object?> get props => [id, name];
}
