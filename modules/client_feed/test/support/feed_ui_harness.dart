// What the UI tests of the feed share: the Feed tab hosted as the app hosts
// it, and a few seeded events.
import 'package:auto_route/auto_route.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The path the Feed tab is pumped at.
const feedTestPath = '/feed';

final PageInfo _feedPage = PageInfo(
  'FeedTestRoute',
  builder: (_) => const Scaffold(body: FeedView()),
);

/// The Feed tab content as a page of a test-only route: the app puts
/// `FeedView` in a tab of the main shell, which the pump does not build.
final List<AutoRoute> feedTestRoutes = [
  AutoRoute(page: _feedPage, path: feedTestPath),
];

/// Pumps the real `FeedView` (real blocs, use cases and repositories over
/// the fakes) at phone size.
Future<ClientTestRouter> pumpFeed(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) => pumpClientRoutes(
  tester,
  routes: feedTestRoutes,
  path: feedTestPath,
  locale: locale,
  size: size,
  textScale: textScale,
);

/// An event [days] days ahead (Almaty noon plus [hour] hours).
DateTime feedStart({int days = 3, int hour = 0}) => DateTime.utc(
  DateTime.now().year,
  DateTime.now().month,
  DateTime.now().day,
  7,
).add(Duration(days: days, hours: hour));

/// The localizations of the feed for [locale].
Future<ClientFeedLocalizations> feedL10n(Locale locale) =>
    ClientFeedLocalizations.delegate.load(locale);

/// Scrolls the feed until [target] is on screen: the header, the chips and
/// the sections of the feed push what sits lower out of the built range.
Future<void> scrollFeedTo(WidgetTester tester, Finder target) =>
    tester.scrollUntilVisible(
      target,
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
