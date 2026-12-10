// The filter sheet and its entry points (BRQ-03 S3, R5, R7, A9, AC4, AC5,
// AC12; spec 103-5): a guest and a signed-in user alike (BRQ-03 4.2), real
// blocs, use cases and repositories over the fake server.
import 'package:client_feed/client_feed.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../support/feed_ui_harness.dart';

const _viewers = [ClientViewer.guest, ClientViewer.signedIn()];
const _tall = Size(360, 4000);

FakeFeedRemoteDataSource get _feed => sl<FakeFeedRemoteDataSource>();

Finder _filterButton() => find.byWidgetPredicate(
  (widget) => widget is KezinIconButton && widget.icon == KezinIcons.filter,
);

Finder _inSheet(Finder matching) => find.descendant(
  of: find.byType(KezinMobileFilterPanel),
  matching: matching,
);

/// Two events with free seats, one full, one Russian-only, one in Astana.
List<FakeFeedEvent> _events() => [
  FakeFeedEvent(
    id: 'open',
    title: 'Open run',
    startAt: feedStart(),
    languages: const ['ru', 'kk'],
  ),
  FakeFeedEvent(
    id: 'full',
    title: 'Full run',
    startAt: feedStart(days: 4),
    isFull: true,
    joinedCount: 9,
  ),
  FakeFeedEvent(
    id: 'music',
    title: 'Music night',
    startAt: feedStart(days: 5),
    categoryId: 'cat-music',
    categoryName: 'Music',
    languages: const ['en'],
  ),
  FakeFeedEvent(
    id: 'astana',
    title: 'Astana walk',
    startAt: feedStart(days: 6),
    cityId: 'city-astana',
    cityName: 'Astana',
  ),
];

/// Whether "Reset" of the sheet can be tapped (the draft differs from none).
bool _resetEnabled(WidgetTester tester, ClientFeedLocalizations l10n) =>
    tester
        .widget<KezinButton>(
          find.ancestor(
            of: find.text(l10n.filtersReset),
            matching: find.byType(KezinButton),
          ),
        )
        .onPressed !=
    null;

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(_filterButton());
  await settleClient(tester);
}

Future<void> _apply(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await settleClient(tester);
}

void main() {
  for (final viewer in _viewers) {
    group('as ${viewer.label}', () {
      Future<ClientFeedLocalizations> start(
        WidgetTester tester, {
        Locale locale = const Locale('en'),
      }) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await pumpFeed(tester, locale: locale, size: _tall);
        return feedL10n(locale);
      }

      testWidgets('the sheet offers city, interests, date, language, free '
          'seats; no gender or age filter (S3, R5, AC4)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        for (final title in [
          l10n.filtersSheetTitle,
          l10n.filtersCityTitle,
          l10n.filtersInterestsTitle,
          l10n.filtersDateTitle,
          l10n.filtersLanguageTitle,
          l10n.filtersFreeSeatsTitle,
        ]) {
          expect(find.text(title), findsOneWidget, reason: title);
        }
        for (final option in [
          l10n.filtersDateToday,
          l10n.filtersDateTomorrow,
          l10n.filtersDateWeekend,
          l10n.filtersDateCustom,
          l10n.filtersLanguageKk,
          l10n.filtersLanguageRu,
          l10n.filtersLanguageEn,
        ]) {
          expect(_inSheet(find.text(option)), findsWidgets, reason: option);
        }
        final texts = [
          for (final text in tester.widgetList<Text>(
            _inSheet(find.byType(Text)),
          ))
            ?text.data,
        ];
        expect(
          texts.where(
            RegExp(
              r'gender|\bage\b|\bsex\b|\bwomen\b|\bmen\b|пол\b|возраст|жыныс|жас',
              caseSensitive: false,
            ).hasMatch,
          ),
          isEmpty,
          reason: 'BRQ-03 R5, AC4: no gender or age filter',
        );
        expect(
          _resetEnabled(tester, l10n),
          isFalse,
          reason: 'nothing to reset',
        );
      });

      testWidgets('the live count: "Show N events", hidden while a draft '
          'changes (S3 step 2)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        expect(find.text(l10n.filtersApplyCount(3)), findsOneWidget);
        // Free seats on: the number goes, then the new one comes.
        await tester.tap(find.byType(KezinSwitch).last);
        await tester.pump();
        expect(find.text(l10n.filtersApply), findsOneWidget);
        expect(find.text(l10n.filtersApplyCount(3)), findsNothing);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(
          find.text(l10n.filtersApplyCount(2)),
          findsOneWidget,
          reason: 'AC5',
        );
      });

      testWidgets('a count that fails leaves "Show events" without a number', (
        tester,
      ) async {
        final l10n = await start(tester);
        FakeCallControl.instance.failNext(
          FakeFeedCountRemoteDataSource.countOp,
        );
        await _openSheet(tester);
        expect(find.text(l10n.filtersApply), findsOneWidget);
        expect(find.text(l10n.filtersApplyCount(3)), findsNothing);
      });

      testWidgets('"Has free seats" applied: no full event (AC5), one badge '
          'and one chip (AC12)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(find.byType(KezinSwitch).last);
        await settleClient(tester);
        await _apply(tester, l10n.filtersApplyCount(2));
        expect(find.text('Open run'), findsOneWidget);
        expect(find.text('Full run'), findsNothing);
        expect(_feed.listRequests.last.hasFreeSeats, isTrue);
        expect(find.byType(KezinInputChip), findsOneWidget);
        expect(find.byType(KezinBadge), findsOneWidget);
      });

      testWidgets('2 active filters: the button says 2, two removable chips '
          '(AC12), removing one reloads', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(_inSheet(find.text('Music')));
        await tester.pump();
        await tester.tap(_inSheet(find.text(l10n.filtersLanguageEn)));
        await settleClient(tester);
        await _apply(tester, l10n.filtersApplyCount(1));
        expect(find.byType(KezinInputChip), findsNWidgets(2));
        expect(
          find.bySemanticsLabel(l10n.filtersButtonCount(2)),
          findsOneWidget,
        );
        expect(find.text('Music night'), findsOneWidget);
        expect(find.text('Open run'), findsNothing);
        expect(_feed.listRequests.last.categoryIds, ['cat-music']);
        expect(_feed.listRequests.last.languages, ['en']);
        final before = _feed.listRequests.length;
        // Remove one chip: the remaining filter applies and the feed reloads.
        await tester.tap(
          find
              .descendant(
                of: find.byType(KezinInputChip).first,
                matching: find.byType(GestureDetector),
              )
              .last,
        );
        await settleClient(tester);
        expect(find.byType(KezinInputChip), findsOneWidget);
        expect(_feed.listRequests.length, greaterThan(before));
      });

      testWidgets('the city filter names the city (S3)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(_inSheet(find.text('Astana')));
        await settleClient(tester);
        await _apply(tester, l10n.filtersApplyCount(1));
        expect(_feed.listRequests.last.cityId, 'city-astana');
        expect(find.text('Astana walk'), findsOneWidget);
        expect(find.text('Open run'), findsNothing);
      });

      testWidgets('a date preset: today, tomorrow, weekend resolve to dates '
          '(S3)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(_inSheet(find.text(l10n.filtersDateTomorrow)));
        await settleClient(tester);
        await _apply(tester, l10n.filtersApplyCount(0));
        final request = _feed.listRequests.last;
        expect(request.dateFrom, isNotNull);
        expect(request.dateFrom, request.dateTo);
      });

      testWidgets('own dates open the date-range picker as an overlay above '
          'the sheet (S3)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(_inSheet(find.text(l10n.filtersDateCustom)));
        await settleClient(tester);
        expect(find.text(l10n.filtersDateRangeTitle), findsOneWidget);
        expect(
          find.byType(KezinMobileFilterPanel),
          findsOneWidget,
          reason: 'the sheet is still under the picker',
        );
        await tester.tap(find.text(l10n.filtersDateRangeCancel));
        await settleClient(tester);
        expect(find.text(l10n.filtersDateRangeTitle), findsNothing);
        expect(find.byType(KezinMobileFilterPanel), findsOneWidget);
      });

      testWidgets('Reset clears the draft; Close applies nothing', (
        tester,
      ) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(find.byType(KezinSwitch).last);
        await settleClient(tester);
        expect(_resetEnabled(tester, l10n), isTrue);
        await tester.tap(find.text(l10n.filtersReset));
        await settleClient(tester);
        expect(_resetEnabled(tester, l10n), isFalse);
        await tester.tap(find.byType(KezinSwitch).last);
        await settleClient(tester);
        final before = _feed.listRequests.length;
        // Close: the sheet's close button, nothing is applied.
        await tester.tap(
          find
              .descendant(
                of: find.byType(KezinMobileFilterPanel),
                matching: find.byType(KezinIconButton),
              )
              .first,
        );
        await settleClient(tester);
        expect(find.byType(KezinMobileFilterPanel), findsNothing);
        expect(_feed.listRequests.length, before, reason: 'nothing applied');
        expect(find.byType(KezinInputChip), findsNothing);
        expect(find.text('Full run'), findsOneWidget);
      });

      testWidgets('filters stay on the device: a new start keeps them (R7)', (
        tester,
      ) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(find.byType(KezinSwitch).last);
        await settleClient(tester);
        await _apply(tester, l10n.filtersApplyCount(2));
        await pumpFeed(tester, size: _tall);
        expect(find.byType(KezinInputChip), findsOneWidget);
        expect(find.text('Full run'), findsNothing);
      });

      testWidgets('offline with a filter on: the error state, never a '
          'cached page that ignores it (D5)', (tester) async {
        final l10n = await start(tester);
        await _openSheet(tester);
        await tester.tap(find.byType(KezinSwitch).last);
        await settleClient(tester);
        FakeCallControl.instance.failNextOffline(
          FakeFeedRemoteDataSource.listOp,
        );
        await _apply(tester, l10n.filtersApplyCount(2));
        expect(find.text(l10n.feedOfflineTitle), findsOneWidget);
        expect(find.byType(KezinEventCard), findsNothing);
      });

      testWidgets('the options that cannot load: the sheet shows the error '
          'with Retry', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        FakeCallControl.instance.failNext(
          FakeCatalogRemoteDataSource.categoriesOp,
        );
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        await _openSheet(tester);
        expect(find.text(l10n.filtersErrorTitle), findsOneWidget);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.descendant(
            of: find.byType(KezinStateView),
            matching: find.byType(KezinButton),
          ),
          operation: FakeCatalogRemoteDataSource.categoriesOp,
        );
        expect(find.text(l10n.filtersErrorTitle), findsNothing);
        expect(find.text(l10n.filtersCityTitle), findsOneWidget);
      });
    });
  }

  testWidgets('the sheet in ru has its texts and the count', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _feed.seed(_events());
    await pumpFeed(tester, locale: const Locale('ru'), size: _tall);
    final l10n = await feedL10n(const Locale('ru'));
    await _openSheet(tester);
    expect(find.text(l10n.filtersSheetTitle), findsOneWidget);
    expect(find.text(l10n.filtersApplyCount(3)), findsOneWidget);
  });

  group('layout', () {
    testClientLayouts('the filter sheet', (tester, layout) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      _feed.seed(_events());
      await layout.pump(tester, routes: feedTestRoutes, path: feedTestPath);
      await _openSheet(tester);
      expect(find.byType(KezinMobileFilterPanel), findsOneWidget);
    });
  });
}
