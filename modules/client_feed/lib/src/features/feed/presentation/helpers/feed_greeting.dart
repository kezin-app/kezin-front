import 'package:client_feed/gen/l10n/client_feed_localizations.dart';

/// The greeting of the feed header by the hour on the Almaty clock (BRQ-03
/// S1 step 6): 05-11 morning, 12-17 afternoon, 18-22 evening, 23-04 night.
String feedGreeting(ClientFeedLocalizations l10n, int hour) => switch (hour) {
  >= 5 && < 12 => l10n.feedGreetingMorning,
  >= 12 && < 18 => l10n.feedGreetingDay,
  >= 18 && < 23 => l10n.feedGreetingEvening,
  _ => l10n.feedGreetingNight,
};
