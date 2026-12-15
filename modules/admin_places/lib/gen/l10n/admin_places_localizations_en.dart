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
  String get placesColumnState => 'State';

  @override
  String get placesColumnConfirmed => 'Info confirmed';

  @override
  String get placesColumnUpdated => 'Last change';

  @override
  String get placesColumnActions => 'Actions';

  @override
  String placesActionsSemantics(String name) {
    return 'Actions for $name';
  }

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

  @override
  String get placesAdd => 'Add place';

  @override
  String get placesEdit => 'Edit';

  @override
  String get placesView => 'Open';

  @override
  String placesEditSemantics(String name) {
    return 'Edit $name';
  }

  @override
  String placesViewSemantics(String name) {
    return 'Open $name';
  }

  @override
  String get placeFormBack => 'Back to places';

  @override
  String get placeFormAddTitle => 'Add a place';

  @override
  String get placeFormEditTitle => 'Edit place';

  @override
  String get placeFormLoading => 'Loading the place';

  @override
  String get placeFormLoadErrorTitle => 'The place did not load';

  @override
  String get placeFormMissingDescription =>
      'Go back to the list and pick another place.';

  @override
  String get placeFormReadOnlyRole =>
      'Your role can read the catalog but not change it.';

  @override
  String get placeFormArchivedNotice =>
      'This place is archived. Restore it from the list to change it.';

  @override
  String get placeFormConfirmationNotice =>
      'Changing the hours, the exceptions or the access rules sets the confirmation date to today.';

  @override
  String get placeFormOrganizersNotice =>
      'The server notifies the Organizers of upcoming events that fall outside the new hours, and logs every change with your name and the time.';

  @override
  String get placeFormSectionBasics => 'Kind and place';

  @override
  String get placeFormSectionTexts => 'Texts';

  @override
  String get placeFormSectionLocation => 'Address and map point';

  @override
  String get placeFormSectionHours => 'Opening hours';

  @override
  String get placeFormSectionAccess => 'Access rules';

  @override
  String get placeFormSubtype => 'Subtype';

  @override
  String get placeFormCity => 'City';

  @override
  String get placeFormDistrict => 'District';

  @override
  String get placeFormDistrictHelper =>
      'Leave empty: the district is taken from the map point.';

  @override
  String get placeFormLanguageRu => 'RU';

  @override
  String get placeFormLanguageKk => 'KK';

  @override
  String get placeFormLanguageEn => 'EN';

  @override
  String get placeFormName => 'Name';

  @override
  String get placeFormShortDescription => 'Short description';

  @override
  String get placeFormDescription => 'Description';

  @override
  String get placeFormHowToGet => 'How to get there';

  @override
  String get placeFormTips => 'Tips';

  @override
  String get placeFormTextHelper =>
      'Write the Russian text first; Kazakh and English are optional and are never translated automatically.';

  @override
  String get placeFormAddress => 'Address';

  @override
  String get placeFormChooseOnMap => 'Choose on the map';

  @override
  String placeFormPoint(String lat, String lng) {
    return 'Map point: $lat, $lng';
  }

  @override
  String get placeFormPointMissing => 'No map point chosen yet.';

  @override
  String get placeFormPickerTitle => 'Choose the place';

  @override
  String get placeFormPickerSearch => 'Name or address';

  @override
  String get placeFormPickerSearchHint => 'Type at least two letters';

  @override
  String get placeFormPickerEmpty => 'Nothing found.';

  @override
  String placeFormPickerCoordinates(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get placeFormPickerSelected => 'Chosen place';

  @override
  String get placeFormPickerChoose => 'Choose this place';

  @override
  String get placeFormPickerErrorTitle => 'The search failed';

  @override
  String get placeFormPickerErrorMessage => 'Try again in a moment.';

  @override
  String get placeFormPickerConfirm => 'Done';

  @override
  String get placeFormPickerEmptyValue => 'Choose';

  @override
  String get placeFormHoursTitle => 'Weekly hours';

  @override
  String get placeFormHoursHelper =>
      'Add the intervals a day is open. A day with no interval is closed. A closing time before the opening time means after midnight.';

  @override
  String get placeFormDayClosed => 'Closed';

  @override
  String get placeFormAddInterval => 'Add interval';

  @override
  String placeFormAddIntervalSemantics(String day) {
    return 'Add an interval on $day';
  }

  @override
  String get placeFormOpens => 'Opens';

  @override
  String get placeFormCloses => 'Closes';

  @override
  String placeFormRemoveInterval(String day) {
    return 'Remove the interval on $day';
  }

  @override
  String get placeWeekdayMonday => 'Monday';

  @override
  String get placeWeekdayTuesday => 'Tuesday';

  @override
  String get placeWeekdayWednesday => 'Wednesday';

  @override
  String get placeWeekdayThursday => 'Thursday';

  @override
  String get placeWeekdayFriday => 'Friday';

  @override
  String get placeWeekdaySaturday => 'Saturday';

  @override
  String get placeWeekdaySunday => 'Sunday';

  @override
  String get placeFormExceptionsTitle => 'Exceptions';

  @override
  String get placeFormExceptionsHelper =>
      'Dates on which the hours differ from the week: a holiday, a day off, other hours.';

  @override
  String get placeFormAddException => 'Add exception';

  @override
  String get placeFormExceptionDate => 'Exception date';

  @override
  String get placeFormExceptionClosed => 'Closed that day';

  @override
  String get placeFormExceptionNote => 'Note';

  @override
  String get placeFormRemoveException => 'Remove the exception';

  @override
  String get placeFormSeasonText => 'Season';

  @override
  String get placeFormSeasonStart => 'Season starts';

  @override
  String get placeFormSeasonEnd => 'Season ends';

  @override
  String get placeFormEntryText => 'Entry';

  @override
  String get placeFormPassRequired => 'A pass is required';

  @override
  String get placeFormCategories => 'Event categories';

  @override
  String get placeFormCategoriesAdd => 'Add category';

  @override
  String get placeFormSave => 'Save';

  @override
  String get placeFormConfirm => 'Information is still correct';

  @override
  String get placeFormSaved => 'Place saved';

  @override
  String get placeFormConfirmed => 'The confirmation date is now today';

  @override
  String get placeFormSaveErrorTitle => 'The place was not saved';

  @override
  String get placeFormConfirmErrorTitle => 'The date was not confirmed';

  @override
  String get placeFormIssuesSummary =>
      'Some fields need your attention. They are marked in the form.';

  @override
  String get placeFormIssueRequired => 'This field is required.';

  @override
  String get placeFormIssueTooLong => 'The text is too long.';

  @override
  String get placeFormIssueRussianMissing => 'Write the Russian text first.';

  @override
  String get placeFormIssueInvalid => 'This value is not accepted.';

  @override
  String get placeFormErrorChanged =>
      'Someone else changed this place after you opened it, so nothing was saved. What you typed is still here. Note your changes, open the place again and apply them to the current version.';

  @override
  String get placeFormErrorArchived =>
      'This place is archived. Restore it to change it.';

  @override
  String get placeFormErrorKindFields =>
      'A venue needs opening hours and a nature place needs access rules.';

  @override
  String get placeFormErrorHours =>
      'The opening hours or the exceptions do not add up.';

  @override
  String get placeFormErrorPhoto => 'A photo of this place is not accepted.';

  @override
  String get placeFormErrorPhotoAlt =>
      'Every photo needs alt text in Russian, Kazakh and English.';

  @override
  String get placeFormErrorCatalog =>
      'A city, district or category is not in the catalog.';

  @override
  String get placeFormErrorValidation =>
      'Some values are not accepted. Review the form and try again.';

  @override
  String get placeFormSectionPhotos => 'Photos';

  @override
  String get placeFormPhotosHelper =>
      'Up to 10 photos, JPEG, PNG or HEIC, up to 10 MB each. The first photo is the cover. Every photo needs alt text in Russian, Kazakh and English.';

  @override
  String get placeFormPhotosFull =>
      'The place has 10 photos. Remove one to add another.';

  @override
  String get placeFormPhotoUploadLabel => 'Add a photo';

  @override
  String get placeFormPhotoUploadHint => 'Drop a file here or choose one';

  @override
  String get placeFormPhotoChoose => 'Choose a file';

  @override
  String get placeFormPhotoRequirements => 'JPEG, PNG or HEIC, up to 10 MB';

  @override
  String get placeFormPhotoUploading => 'Uploading the photo';

  @override
  String get placeFormPhotoRetry => 'Try again';

  @override
  String get placeFormPhotoDismiss => 'Dismiss';

  @override
  String get placeFormPhotoCover => 'Cover';

  @override
  String placeFormPhotoPosition(int position, int count) {
    return 'Photo $position of $count';
  }

  @override
  String get placeFormPhotoAlt => 'Alt text';

  @override
  String get placeFormPhotoAltHelper =>
      'Describe the photo for people who use a screen reader.';

  @override
  String get placeFormPhotoAltMissing =>
      'Write the alt text in Russian, Kazakh and English.';

  @override
  String placeFormPhotoMoveUp(int position) {
    return 'Move photo $position up';
  }

  @override
  String placeFormPhotoMoveDown(int position) {
    return 'Move photo $position down';
  }

  @override
  String placeFormPhotoRemove(int position) {
    return 'Remove photo $position';
  }

  @override
  String placeFormPhotoDrag(int position) {
    return 'Drag photo $position to change the order';
  }

  @override
  String get placeFormPhotoErrorTooLarge => 'The file is larger than 10 MB.';

  @override
  String get placeFormPhotoErrorFormat => 'Use a JPEG, PNG or HEIC file.';

  @override
  String get placeFormPhotoErrorUnreadable =>
      'The file could not be read as an image.';

  @override
  String get placeFormPhotoErrorMissing =>
      'The file did not reach the server. Try again.';

  @override
  String get placeFormPhotoErrorUnavailable =>
      'The photo storage is unavailable. Try again in a moment.';
}
