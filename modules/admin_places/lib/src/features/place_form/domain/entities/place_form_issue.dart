import 'package:equatable/equatable.dart';

/// The fields of the place form a rule can refuse.
enum PlaceFormField {
  nameRu,
  nameKk,
  nameEn,
  shortDescription,
  description,
  address,
  point,
  openingHours,
  hoursException,
  season,
  entryText,
  howToGet,
  tips,
}

/// Why a field is refused.
enum PlaceFormIssueKind {
  /// Nothing was entered.
  required,

  /// Over the limit of the contract.
  tooLong,

  /// Kazakh or English was written without the Russian text (Q-PLACES-1).
  russianMissing,

  /// A value the contract does not accept (a time, a date, a range).
  invalid,
}

/// What the form shows under a field.
class PlaceFormIssue extends Equatable {
  const PlaceFormIssue(this.field, this.kind);

  final PlaceFormField field;
  final PlaceFormIssueKind kind;

  @override
  List<Object?> get props => [field, kind];
}

/// The limits the form and the use case share (`AdminPlaceUpsertRequest`).
abstract final class PlaceFormRules {
  static const nameMaxLength = 120;
  static const textMaxLength = 2000;
  static const addressMinLength = 3;
  static const addressMaxLength = 300;
  static const maxPhotos = 10;
  static const altTextMaxLength = 120;
}
