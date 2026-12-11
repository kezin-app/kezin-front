import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:intl/intl.dart';

/// Writes what the server sends about a place in the interface language.
/// Display only: the confirmation date and the 90-day flag are the server's.
class PlaceFormatter {
  const PlaceFormatter(this.l10n);

  final AdminPlacesLocalizations l10n;

  /// "Info confirmed on {date}", or "Info never confirmed" for a place whose
  /// information was never confirmed (D-13; user decision 2026-11-27, Q14).
  String confirmation(Place place) {
    final value = place.checkedAt;
    if (value == null) return l10n.placeNeverConfirmed;
    final parsed = DateTime.tryParse(value);
    return l10n.placeConfirmedOn(
      parsed == null ? value : DateFormat.yMMMd(l10n.localeName).format(parsed),
    );
  }

  /// The date alone, for the column "Info confirmed", or "Info never
  /// confirmed".
  String confirmationShort(Place place) {
    final value = place.checkedAt;
    if (value == null) return l10n.placeNeverConfirmed;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? value
        : DateFormat.yMMMd(l10n.localeName).format(parsed);
  }

  String date(DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());
}
