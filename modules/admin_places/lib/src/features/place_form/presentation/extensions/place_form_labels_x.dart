import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

extension PlaceWeekdayLabelX on PlaceWeekday {
  String label(AdminPlacesLocalizations l10n) => switch (this) {
    PlaceWeekday.monday => l10n.placeWeekdayMonday,
    PlaceWeekday.tuesday => l10n.placeWeekdayTuesday,
    PlaceWeekday.wednesday => l10n.placeWeekdayWednesday,
    PlaceWeekday.thursday => l10n.placeWeekdayThursday,
    PlaceWeekday.friday => l10n.placeWeekdayFriday,
    PlaceWeekday.saturday => l10n.placeWeekdaySaturday,
    PlaceWeekday.sunday => l10n.placeWeekdaySunday,
  };
}

/// What a field of the form says when the rules refuse it.
extension PlaceFormIssueKindLabelX on PlaceFormIssueKind {
  String label(AdminPlacesLocalizations l10n) => switch (this) {
    PlaceFormIssueKind.required => l10n.placeFormIssueRequired,
    PlaceFormIssueKind.tooLong => l10n.placeFormIssueTooLong,
    PlaceFormIssueKind.russianMissing => l10n.placeFormIssueRussianMissing,
    PlaceFormIssueKind.invalid => l10n.placeFormIssueInvalid,
  };
}

extension PlaceFormIssuesX on List<PlaceFormIssue> {
  /// The text under [field], or null when nothing refuses it.
  String? textOf(PlaceFormField field, AdminPlacesLocalizations l10n) {
    for (final issue in this) {
      if (issue.field == field) return issue.kind.label(l10n);
    }
    return null;
  }

  /// Whether the alt text of the photo at [index] is refused.
  bool refusesAltText(int index) => any(
    (issue) =>
        issue.field == PlaceFormField.photoAltText && issue.photoIndex == index,
  );
}

/// What the server's stable error codes of the place form say to staff
/// (never the message text of the server).
extension PlaceFormFailureTextX on Failure {
  String? get placeFormErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  String placeFormMessage(AdminPlacesLocalizations l10n) {
    if (isForbidden) return l10n.placesErrorForbidden;
    if (this is NoConnectionFailure) return l10n.placesOfflineTitle;
    return switch (placeFormErrorCode) {
      'PLACE_NOT_FOUND' => l10n.placesErrorNotFound,
      'PLACE_CHANGED' => l10n.placeFormErrorChanged,
      'PLACE_ARCHIVED' => l10n.placeFormErrorArchived,
      'PLACE_KIND_FIELDS_INVALID' => l10n.placeFormErrorKindFields,
      'PLACE_HOURS_INVALID' => l10n.placeFormErrorHours,
      'PLACE_PHOTO_INVALID' => l10n.placeFormErrorPhoto,
      'MEDIA_TOO_LARGE' => l10n.placeFormPhotoErrorTooLarge,
      'MEDIA_UNSUPPORTED_FORMAT' => l10n.placeFormPhotoErrorFormat,
      'MEDIA_UNREADABLE' => l10n.placeFormPhotoErrorUnreadable,
      'MEDIA_UPLOAD_MISSING' => l10n.placeFormPhotoErrorMissing,
      'MEDIA_NOT_FOUND' => l10n.placeFormPhotoErrorMissing,
      'DEPENDENCY_UNAVAILABLE' => l10n.placeFormPhotoErrorUnavailable,
      'PLACE_PHOTO_ALT_TEXT_REQUIRED' => l10n.placeFormErrorPhotoAlt,
      'CATALOG_ITEM_INVALID' => l10n.placeFormErrorCatalog,
      'VALIDATION_ERROR' => l10n.placeFormErrorValidation,
      _ => l10n.placesError,
    };
  }
}
