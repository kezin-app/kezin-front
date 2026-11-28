import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the registration shows (BRQ-01 S5.1, S5.4): the current legal
/// documents and the catalogs of cities and interests.
class RegistrationData extends Equatable {
  const RegistrationData({
    required this.documents,
    required this.cities,
    required this.categories,
    required this.defaultCityId,
  });

  /// One per [LegalDocumentType], each required type present.
  final List<LegalDocument> documents;

  /// Never empty.
  final List<CatalogCity> cities;

  /// The interests; may be empty, then none is offered.
  final List<CatalogCategory> categories;

  /// The city preselected for confirmation (Almaty).
  final String defaultCityId;

  /// The current version of [type].
  LegalDocument? document(LegalDocumentType type) {
    for (final document in documents) {
      if (document.type == type) return document;
    }
    return null;
  }

  @override
  List<Object?> get props => [documents, cities, categories, defaultCityId];
}
