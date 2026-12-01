// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_places_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminPlacesLocalizationsEn extends AdminPlacesLocalizations {
  AdminPlacesLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get placesTitle => 'Places';

  @override
  String get placesDescription =>
      'The catalog of popular places that Organizers pick for their events.';

  @override
  String get placesTableLabel => 'Places table';

  @override
  String get placesArchiveNotice =>
      'An archived place disappears from the picker. Events that already use it keep their address.';

  @override
  String get placesRefresh => 'Refresh';

  @override
  String get placesRetry => 'Retry';

  @override
  String get placesFilterAll => 'All';

  @override
  String get placesFilterActive => 'Active';

  @override
  String get placesFilterArchived => 'Archived';

  @override
  String get placesFilterNotConfirmed => 'Not confirmed for 90 days only';

  @override
  String get placesColumnName => 'Name';

  @override
  String get placesColumnKind => 'Kind';

  @override
  String get placesColumnSubtype => 'Subtype';

  @override
  String get placesColumnDistrict => 'District';

  @override
  String get placesColumnState => 'State';

  @override
  String get placesColumnConfirmed => 'Information';

  @override
  String get placesColumnUpdated => 'Last change';

  @override
  String get placesColumnActions => 'Actions';

  @override
  String get placeKindNature => 'Nature';

  @override
  String get placeKindVenue => 'Venue';

  @override
  String get placeSubtypeMountain => 'Mountain';

  @override
  String get placeSubtypeTrail => 'Trail';

  @override
  String get placeSubtypePark => 'Park';

  @override
  String get placeSubtypeLake => 'Lake';

  @override
  String get placeSubtypeCafe => 'Cafe';

  @override
  String get placeSubtypeAnticafe => 'Anticafe';

  @override
  String get placeSubtypeSportsHall => 'Sports hall';

  @override
  String get placeSubtypeStudio => 'Studio';

  @override
  String get placeSubtypeOther => 'Other';

  @override
  String get placeStateActive => 'Active';

  @override
  String get placeStateArchived => 'Archived';

  @override
  String placeConfirmedOn(String date) {
    return 'Info confirmed on $date';
  }

  @override
  String get placeNeverConfirmed => 'Info never confirmed';

  @override
  String get placeNotConfirmed90Days => 'Not confirmed for 90 days';

  @override
  String get placesEmptyTitle => 'No places';

  @override
  String get placesEmptyDescription => 'No place matches these filters.';

  @override
  String get placesErrorTitle => 'Places did not load';

  @override
  String get placesErrorDescription => 'Try again in a moment.';

  @override
  String get placesOfflineTitle => 'No connection';

  @override
  String get placesOfflineDescription =>
      'Connect to the internet and try again.';

  @override
  String placesPagination(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get placesArchive => 'Archive';

  @override
  String get placesRestore => 'Restore';

  @override
  String placesArchiveSemantics(String name) {
    return 'Archive $name';
  }

  @override
  String placesRestoreSemantics(String name) {
    return 'Restore $name';
  }

  @override
  String get placesArchiveTitle => 'Archive this place?';

  @override
  String get placesArchiveDescription =>
      'The place disappears from the picker. Events that already use it keep their address and place card.';

  @override
  String get placesRestoreTitle => 'Restore this place?';

  @override
  String get placesRestoreDescription => 'The place returns to the picker.';

  @override
  String get placesReasonLabel => 'Reason';

  @override
  String get placesReasonHelper =>
      '5 to 1000 characters. The server logs it with your name and the time.';

  @override
  String get placesReasonError => 'Enter 5 to 1000 characters.';

  @override
  String get placesCancel => 'Cancel';

  @override
  String get placesArchived => 'Place archived';

  @override
  String get placesRestored => 'Place restored';

  @override
  String get placesActionErrorTitle => 'The change was not saved';

  @override
  String get placesError => 'Something went wrong. Try again.';

  @override
  String get placesErrorForbidden => 'Your role cannot change places.';

  @override
  String get placesErrorNotFound => 'This place no longer exists.';

  @override
  String get placesErrorArchived => 'This place is already archived.';

  @override
  String get placesErrorNotArchived => 'This place is not in the archive.';

  @override
  String get placesErrorReason =>
      'Review the reason: it needs 5 to 1000 characters.';

  @override
  String get placesErrorSort => 'This sort order is not available.';
}
