import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// What the server's stable error codes of the place operations say to staff
/// (never the message text of the server).
extension PlaceFailureTextX on Failure {
  String? get placeErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// Whether the place is gone or already in the wanted state: the list
  /// reloads and shows why.
  bool get isPlaceStale =>
      placeErrorCode == 'PLACE_NOT_FOUND' ||
      placeErrorCode == 'PLACE_ARCHIVED' ||
      placeErrorCode == 'PLACE_NOT_ARCHIVED';

  String placeMessage(AdminPlacesLocalizations l10n) {
    if (isForbidden) return l10n.placesErrorForbidden;
    if (this is NoConnectionFailure) return l10n.placesOfflineTitle;
    return switch (placeErrorCode) {
      'PLACE_NOT_FOUND' => l10n.placesErrorNotFound,
      'PLACE_ARCHIVED' => l10n.placesErrorArchived,
      'PLACE_NOT_ARCHIVED' => l10n.placesErrorNotArchived,
      'VALIDATION_ERROR' => l10n.placesErrorReason,
      'INVALID_SORT_KEY' => l10n.placesErrorSort,
      _ => l10n.placesError,
    };
  }
}
