// The home of the Feed tab (BRQ-03 S1 step 6, S2, S6, AC14; spec 103-11):
// the greeting header, the title, the category chips, the section headers
// with "All" and "Near you", on the real blocs, use cases and repositories
// over the fake server.
import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_greeting.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

const _tall = Size(360, 3000);
const _viewers = [ClientViewer.guest, ClientViewer.signedIn()];

FakeFeedRemoteDataSource get _feed => sl<FakeFeedRemoteDataSource>();

FakeLocationPlatform get _platform => sl<FakeLocationPlatform>();

List<FakeFeedEvent> _events() => [
  FakeFeedEvent(
    id: 'music',
    title: 'Music night',
    startAt: feedStart(),
    categoryId: 'cat-music',
    categoryName: 'Music',
    timeGroup: 'today',
  ),
  FakeFeedEvent(
    id: 'run',
    title: 'Morning run',
    startAt: feedStart(days: 5),
  ),
];

Finder _chip(String label) => find.widgetWithText(KezinFilterChip, label);

Finder _section(String title) => find.widgetWithText(KezinSectionHeader, title);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<KezinFilterChip>(_chip(label)).selected;

void main() {
  group('the greeting by the hour in Almaty (S1 step 6)', () {
    const hours = {
      4: 'Good night',
      5: 'Good morning',
      11: 'Good morning',
      12: 'Good afternoon',
      17: 'Good afternoon',
      18: 'Good evening',
      22: 'Good evening',
      23: 'Good night',
      0: 'Good night',
    };
    for (final MapEntry(key: hour, value: greeting) in hours.entries) {
      test('$hour:00 is "$greeting"', () async {
        final l10n = await ClientFeedLocalizations.delegate.load(
          const Locale('en'),
        );
        expect(feedGreeting(l10n, hour), greeting);
      });
    }

    test('ru and kk have all four', () async {
      for (final locale in const [Locale('ru'), Locale('kk')]) {
        final l10n = await ClientFeedLocalizations.delegate.load(locale);
        expect({
          for (final h in [5, 12, 18, 23]) feedGreeting(l10n, h),
        }, hasLength(4));
      }
    });
  });

  for (final viewer in _viewers) {
    group('as ${viewer.label}', () {
      Future<ClientFeedLocalizations> start(
        WidgetTester tester, {
        List<FakeFeedEvent>? events,
      }) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(events ?? _events());
        await pumpFeed(tester, size: _tall);
        return feedL10n(const Locale('en'));
      }

      testWidgets('the header greets, names the city, and the title asks or '
          'invites', (tester) async {
        final l10n = await start(tester);
        final greetings = {
          l10n.feedGreetingMorning,
          l10n.feedGreetingDay,
          l10n.feedGreetingEvening,
          l10n.feedGreetingNight,
        };
        expect(
          greetings.where(
            (greeting) => find.text(greeting).evaluate().isNotEmpty,
          ),
          hasLength(1),
        );
        expect(find.text('Almaty'), findsWidgets);
        expect(
          find.text(
            viewer.isSignedIn ? l10n.feedTitleUser : l10n.feedTitleGuest,
          ),
          findsOneWidget,
        );
      });

      testWidgets('the first chip is "${viewer.isSignedIn ? 'For you' : 'All'}"'
          ' and selected while no category is chosen (AC14)', (tester) async {
        final l10n = await start(tester);
        final first = viewer.isSignedIn
            ? l10n.feedChipForYou
            : l10n.feedChipAll;
        expect(_selected(tester, first), isTrue);
        expect(_selected(tester, 'Music'), isFalse);
        expect(_selected(tester, 'Sport'), isFalse);
      });

      testWidgets('a category chip lists only that category, the filter '
          'button counts 1, and the first chip lists all again (AC14)', (
        tester,
      ) async {
        final l10n = await start(tester);
        final first = viewer.isSignedIn
            ? l10n.feedChipForYou
            : l10n.feedChipAll;
        expect(find.byType(KezinEventCard), findsNWidgets(2));

        await tester.tap(_chip('Music'));
        await settleClient(tester);
        expect(_feed.listRequests.last.categoryIds, ['cat-music']);
        expect(find.byType(KezinEventCard), findsOneWidget);
        expect(find.text('Music night'), findsOneWidget);
        expect(_selected(tester, 'Music'), isTrue);
        expect(_selected(tester, first), isFalse);
        expect(
          find.descendant(
            of: find.byType(KezinBadge),
            matching: find.text('1'),
          ),
          findsOneWidget,
        );

        await tester.tap(_chip(first));
        await settleClient(tester);
        expect(_feed.listRequests.last.categoryIds, isEmpty);
        expect(find.byType(KezinEventCard), findsNWidgets(2));
        expect(_selected(tester, first), isTrue);
        expect(find.byType(KezinBadge), findsNothing);
      });

      testWidgets('tapping the selected category chip clears it (AC14)', (
        tester,
      ) async {
        await start(tester);
        await tester.tap(_chip('Music'));
        await settleClient(tester);
        await tester.tap(_chip('Music'));
        await settleClient(tester);
        expect(_feed.listRequests.last.categoryIds, isEmpty);
        expect(find.byType(KezinEventCard), findsNWidgets(2));
      });

      testWidgets('"All" of the Today section applies that date and then goes '
          'with the date filter; "Later" has none (S1 step 6)', (tester) async {
        final l10n = await start(tester);
        final today = FeedFilters.formatDate(almatyTodayForTest());
        expect(
          find.descendant(
            of: _section(l10n.feedTimeGroupToday),
            matching: find.text(l10n.feedAll),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _section(l10n.feedTimeGroupLater),
            matching: find.text(l10n.feedAll),
          ),
          findsNothing,
        );

        await tester.tap(
          find.descendant(
            of: _section(l10n.feedTimeGroupToday),
            matching: find.text(l10n.feedAll),
          ),
        );
        await settleClient(tester);
        final request = _feed.listRequests.last;
        expect(request.dateFrom, today);
        expect(request.dateTo, today);
        expect(
          find.descendant(
            of: find.byType(KezinSectionHeader),
            matching: find.text(l10n.feedAll),
          ),
          findsNothing,
          reason: 'a date filter is set: no section offers one',
        );
      });

      testWidgets('"Near you" says nothing is chosen yet and offers "Show"', (
        tester,
      ) async {
        final l10n = await start(tester);
        expect(find.text(l10n.feedNearYouTitle), findsOneWidget);
        expect(find.text(l10n.feedNearYouNothing), findsOneWidget);
        expect(find.text(l10n.feedNearYouShow), findsOneWidget);
        expect(_feed.listRequests.last.districtId, isNull);
        expect(_feed.listRequests.last.nearLat, isNull);
      });

      testWidgets('"Show", "Allow": the approximate position reaches the feed '
          'request, with a snackbar (S6, R8)', (tester) async {
        final l10n = await start(tester);
        await tester.tap(find.text(l10n.feedNearYouShow));
        await settleClient(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        final request = _feed.listRequests.last;
        expect(request.nearLat, 43.24);
        expect(request.nearLng, 76.95);
        expect(request.districtId, isNull);
        expect(find.text(l10n.feedNearYouApplied), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(l10n.feedNearYouPoint), findsOneWidget);
        expect(find.text(l10n.feedNearYouChange), findsOneWidget);
      });

      testWidgets('a district chosen in the picker reaches the feed request '
          'and is named; "Change district" opens the picker again (S6.2)', (
        tester,
      ) async {
        final l10n = await start(tester);
        _platform.dialogAnswer = DeviceLocationPermission.askable;
        await tester.tap(find.text(l10n.feedNearYouShow));
        await settleClient(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        await tester.tap(find.text('Bostandyk'));
        await settleClient(tester);
        expect(_feed.listRequests.last.districtId, 'd-bostandyk');
        expect(_feed.listRequests.last.nearLat, isNull);
        expect(
          find.text(l10n.feedNearYouDistrict('Bostandyk')),
          findsOneWidget,
        );
        expect(find.text(l10n.feedNearYouApplied), findsOneWidget);

        await tester.tap(find.text(l10n.feedNearYouChange));
        await settleClient(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
        await tester.tap(find.text('Almaly'));
        await settleClient(tester);
        expect(_feed.listRequests.last.districtId, 'd-almaly');
      });

      testWidgets('a district kept on the device is sent without a snackbar '
          'and without asking again', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        final storage = sl<LocalStorage>();
        await storage.write(key: 'near_you_district_id', value: 'd-medeu');
        await storage.write(key: 'near_you_district_name', value: 'Medeu');
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        expect(_feed.listRequests.last.districtId, 'd-medeu');
        expect(find.text(l10n.feedNearYouDistrict('Medeu')), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
      });
    });
  }
}

/// Today on the Almaty calendar, as the filters compute it.
DateTime almatyTodayForTest() {
  final now = almatyNow();
  return DateTime.utc(now.year, now.month, now.day);
}
