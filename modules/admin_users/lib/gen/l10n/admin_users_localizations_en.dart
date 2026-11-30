// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminUsersLocalizationsEn extends AdminUsersLocalizations {
  AdminUsersLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get usersTitle => 'Users';

  @override
  String get usersRefresh => 'Refresh';

  @override
  String get usersSearchHint => 'Phone, display name, user ID or event ID';

  @override
  String get usersSearch => 'Search';

  @override
  String get usersSearchHelp =>
      'A search by phone is recorded in the access log with the masked number.';

  @override
  String get usersSearchByLabel => 'Search by';

  @override
  String get usersSearchByAuto => 'Automatic';

  @override
  String get usersSearchByPhone => 'Phone';

  @override
  String get usersSearchByDisplayName => 'Display name';

  @override
  String get usersSearchByUserId => 'User ID';

  @override
  String get usersSearchByEventId => 'Event ID';

  @override
  String get usersFilters => 'Filters';

  @override
  String usersFiltersWithCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Narrow the list of users';

  @override
  String get usersFiltersReset => 'Reset';

  @override
  String get usersFiltersApply => 'Apply';

  @override
  String get usersFilterStatus => 'User status';

  @override
  String get usersFilterStatusAll => 'All statuses';

  @override
  String get usersFilterStatusActive => 'Active';

  @override
  String get usersFilterStatusBlocked => 'Blocked';

  @override
  String get usersColumnName => 'Display name';

  @override
  String get usersColumnPhone => 'Phone';

  @override
  String get usersColumnStatus => 'Status';

  @override
  String get usersColumnRegistered => 'Registered';

  @override
  String get usersErasedName => 'Erased account';

  @override
  String get usersNoPhone => 'No phone';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Active';

  @override
  String get usersStatusSuspended => 'Suspended';

  @override
  String get usersStatusBanned => 'Banned';

  @override
  String get usersStatusDeletionRequested => 'Deletion requested';

  @override
  String get usersStatusDeleted => 'Deleted';

  @override
  String get usersEmptyTitle => 'No users found';

  @override
  String get usersEmptyDescription => 'There are no accounts yet.';

  @override
  String get usersEmptyFilteredDescription =>
      'Nothing matches this search or filter. Check the text and the search type.';

  @override
  String get usersErrorTitle => 'The users could not be loaded';

  @override
  String get usersErrorDescription => 'Try again in a moment.';

  @override
  String get usersOfflineTitle => 'No connection';

  @override
  String get usersOfflineDescription => 'Check your connection and try again.';

  @override
  String get usersSearchRefusedTitle => 'This search cannot be run';

  @override
  String get usersErrorSearchInvalid =>
      'The search text does not fit the search type: a phone is written with the country code (+7…), an ID is a UUID, and the text is up to 100 characters.';

  @override
  String get usersRetry => 'Try again';

  @override
  String get usersOpenUnavailable => 'The profile is not available yet.';

  @override
  String usersPagination(int page, int total) {
    return 'Page $page of $total';
  }
}
