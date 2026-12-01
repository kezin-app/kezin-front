import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:intl/intl.dart';

/// Writes what the server sends about a place in the interface language.
/// Display only: the confirmation date and the 90-day flag are the server's.
class PlaceFormFormatter {
  const PlaceFormFormatter(this.l10n);

  final AdminPlacesLocalizations l10n;

  /// "Info confirmed on {date}", or "Info never confirmed".
  String confirmation(PlaceDetails place) {
    final value = place.checkedAt;
    if (value == null) return l10n.placeNeverConfirmed;
    final parsed = DateTime.tryParse(value);
    return l10n.placeConfirmedOn(
      parsed == null ? value : DateFormat.yMMMd(l10n.localeName).format(parsed),
    );
  }
}
