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

  /// The alt text of a photo (see [PlaceFormIssue.photoIndex]).
  photoAltText,

  /// The photos as a whole: more than 10.
  photos,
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
  const PlaceFormIssue(this.field, this.kind, {this.photoIndex});

  final PlaceFormField field;
  final PlaceFormIssueKind kind;

  /// The photo (0-based) an alt text issue is about.
  final int? photoIndex;

  @override
  List<Object?> get props => [field, kind, photoIndex];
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
