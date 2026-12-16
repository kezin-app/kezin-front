// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientFeedLocalizationsEn extends ClientFeedLocalizations {
  ClientFeedLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String onboardingTitle(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get onboardingDescription =>
      'Pick your city and what you like, and the feed will fit you. You can skip this. Your choices stay on this phone and no account is needed.';

  @override
  String get onboardingCityLabel => 'City';

  @override
  String get onboardingInterestsTitle => 'Interests';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingRetry => 'Try again';

  @override
  String get onboardingLoadingTitle => 'Loading';

  @override
  String get onboardingOfflineTitle => 'No connection';

  @override
  String get onboardingErrorTitle => 'Could not load the options';

  @override
  String get onboardingLoadingDescription => 'Just a moment.';

  @override
  String get nearYouExplanationTitle => 'Show events near you?';

  @override
  String get nearYouExplanationBody =>
      'The app uses your approximate location only to put events closest to you first. Your location stays on your phone and is not stored.';

  @override
  String get nearYouExplanationAllow => 'Allow';

  @override
  String get nearYouExplanationNotNow => 'Not now';

  @override
  String get districtPickerTitle => 'Choose a district';

  @override
  String get districtPickerDescription =>
      'Events in this district come first in your feed.';

  @override
  String get districtPickerLoading => 'Loading districts';

  @override
  String get districtPickerRetry => 'Try again';

  @override
  String get districtPickerOfflineTitle => 'No connection';

  @override
  String get districtPickerErrorTitle => 'Could not load districts';

  @override
  String get districtPickerEmptyTitle => 'No districts yet';

  @override
  String get districtPickerEmptyDescription =>
      'The feed shows events of the whole city.';

  @override
  String get nearYouSettingsTitle => 'Location is off for the app';

  @override
  String get nearYouSettingsMessage =>
      'Your chosen district is used. To use your location, turn it on in the settings.';

  @override
  String get nearYouSettingsOpen => 'Open settings';

  @override
  String get feedTimeGroupToday => 'Today';

  @override
  String get feedTimeGroupTomorrow => 'Tomorrow';

  @override
  String get feedTimeGroupThisWeekend => 'This weekend';

  @override
  String get feedTimeGroupLater => 'Later';

  @override
  String get feedEnd => 'That\'s all for now';

  @override
  String get feedRetry => 'Try again';

  @override
  String get feedLoadingTitle => 'Loading events';

  @override
  String get feedLoadingDescription => 'Just a moment.';

  @override
  String get feedErrorTitle => 'Couldn\'t load the feed';

  @override
  String get feedOfflineTitle => 'No connection';

  @override
  String get feedOfflineDescription => 'Connect to the internet and try again.';

  @override
  String get feedRateLimitedTitle => 'Too many requests';

  @override
  String get feedRateLimitedDescription => 'Try again in a minute.';

  @override
  String get feedEmptyTitle => 'No events yet';

  @override
  String get feedEmptyDescription => 'New events will appear here.';

  @override
  String get feedOfflineBanner =>
      'No connection. Showing the events loaded last.';

  @override
  String get feedRefreshFailed => 'Couldn\'t refresh the feed';

  @override
  String get feedLoadMoreFailed => 'Couldn\'t load more events';

  @override
  String feedCardSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '$count seat left',
    );
    return '$_temp0';
  }

  @override
  String get feedCardWaitlist => 'Waitlist';

  @override
  String get feedCardGoing => 'You\'re going';

  @override
  String get feedCardRequested => 'Requested';

  @override
  String feedCardWaitlistPosition(int position) {
    return 'Waitlist: #$position';
  }

  @override
  String get feedCardCancelled => 'Cancelled';

  @override
  String feedCardParticipants(int participants, int capacity) {
    return '$participants of $capacity going';
  }

  @override
  String feedCardOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
    );
    return '$_temp0 · attendance $rate';
  }

  @override
  String feedCardAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get feedCardAttendanceNone => '—';

  @override
  String get feedCardCommercial => 'Commercial';

  @override
  String get feedModeTitle => 'Non-personalized feed';

  @override
  String get feedModeDescription => 'Only by time, without your interests';

  @override
  String get filtersButton => 'Filters';

  @override
  String filtersButtonCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get filtersSheetTitle => 'Filters';

  @override
  String get filtersCityTitle => 'City';

  @override
  String get filtersInterestsTitle => 'Interests';

  @override
  String get filtersDateTitle => 'Date';

  @override
  String get filtersDateToday => 'Today';

  @override
  String get filtersDateTomorrow => 'Tomorrow';

  @override
  String get filtersDateWeekend => 'Weekend';

  @override
  String get filtersDateCustom => 'Own dates';

  @override
  String filtersDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get filtersDateRangeTitle => 'Choose dates';

  @override
  String get filtersDateRangeApply => 'Apply';

  @override
  String get filtersDateRangeCancel => 'Cancel';

  @override
  String get filtersLanguageTitle => 'Event language';

  @override
  String get filtersLanguageHelper => 'You can choose several';

  @override
  String get filtersLanguageKk => 'Kazakh';

  @override
  String get filtersLanguageRu => 'Russian';

  @override
  String get filtersLanguageEn => 'English';

  @override
  String get filtersFreeSeatsTitle => 'Seats';

  @override
  String get filtersFreeSeatsLabel => 'Has free seats';

  @override
  String get filtersFreeSeatsDescription => 'Full events are hidden.';

  @override
  String get filtersReset => 'Reset';

  @override
  String get filtersApply => 'Show events';

  @override
  String filtersApplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count events',
      one: 'Show $count event',
    );
    return '$_temp0';
  }

  @override
  String get filtersErrorTitle => 'Couldn\'t load the filters';

  @override
  String get filtersChipFreeSeats => 'Has free seats';

  @override
  String get filtersChipCity => 'City';

  @override
  String get filtersChipInterest => 'Interest';

  @override
  String get feedFilteredEmptyTitle => 'No events match your filters';

  @override
  String get feedFilteredEmptyDescription =>
      'Change the filters or reset them.';

  @override
  String get feedFiltersReset => 'Reset filters';

  @override
  String get searchPlaceholder => 'Find an event, place or activity';

  @override
  String get searchCancel => 'Cancel';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear history';

  @override
  String get searchFrequentTitle => 'Frequent searches';

  @override
  String get searchFrequentKokZhailau => 'Kok-Zhailau';

  @override
  String get searchFrequentMedeu => 'Medeu';

  @override
  String get searchFrequentHike => 'Hike';

  @override
  String get searchFrequentVolleyball => 'Volleyball';

  @override
  String get searchFrequentBoardGames => 'Board games';

  @override
  String get searchFrequentRun => 'Run';

  @override
  String get searchFrequentYoga => 'Yoga';

  @override
  String get searchFrequentEnglish => 'English';

  @override
  String get searchEmptyTitle => 'Nothing found';

  @override
  String get searchEmptyDescription => 'Try other words.';

  @override
  String get searchEmptyFilteredDescription =>
      'Try other words or reset the filters.';

  @override
  String get searchClear => 'Clear search';

  @override
  String get feedCreateEvent => 'Create an event';

  @override
  String get feedWidenFilters => 'Widen filters';

  @override
  String get feedFewTitle => 'Not many events yet';

  @override
  String get feedFewDescription =>
      'Start your own, or widen the filters to see more.';

  @override
  String get feedBeFirstTitle => 'Be the first';

  @override
  String get feedBeFirstDescription =>
      'There are no upcoming events in your city yet. Start one and others can join.';

  @override
  String get popularPlacesTitle => 'Popular places';

  @override
  String get popularPlacesNoEvents => 'No events yet';

  @override
  String get feedSaveFailedAdd => 'Could not save the event. Try again.';

  @override
  String get feedSaveFailedRemove =>
      'Could not remove the event from saved. Try again.';

  @override
  String get feedGreetingMorning => 'Good morning';

  @override
  String get feedGreetingDay => 'Good afternoon';

  @override
  String get feedGreetingEvening => 'Good evening';

  @override
  String get feedGreetingNight => 'Good night';

  @override
  String get feedTitleUser => 'Where to today?';

  @override
  String get feedTitleGuest => 'Find your people offline';

  @override
  String get feedChipForYou => 'For you';

  @override
  String get feedChipAll => 'All';

  @override
  String get feedAll => 'All';

  @override
  String get popularPlacesSubtitle => 'Where people meet most often';

  @override
  String popularPlacesEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
    );
    return '$_temp0';
  }

  @override
  String get feedNearYouTitle => 'Near you';

  @override
  String feedNearYouDistrict(String district) {
    return '$district · approximate';
  }

  @override
  String get feedNearYouPoint => 'Based on your approximate location';

  @override
  String get feedNearYouNothing => 'We\'ll show events in your district';

  @override
  String get feedNearYouChange => 'Change district';

  @override
  String get feedNearYouShow => 'Show';

  @override
  String get feedNearYouApplied => 'Showing events near you';

  @override
  String get feedModeEnabled => 'Non-personalized feed is on';

  @override
  String get feedModeBannerTitle => 'Feed by time';

  @override
  String get feedModeBannerMessage =>
      'Without your interests and activity: only the city and district.';

  @override
  String get feedModeBannerAction => 'Back to my feed';

  @override
  String get feedEndDescription =>
      'Didn\'t find yours? Bring people together yourself: it takes a minute.';

  @override
  String feedGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }
}
