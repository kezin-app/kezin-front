// The Event Location picker and the place details (BRQ-04 S7, R6, R13, R14,
// A19, A21, AC16, AC17; BRQ-14 AC9; spec 105-2): the catalog, the address
// entry, the closed-at-this-time warning and what the picker hands back to
// the form.
import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart'
    show EventCardViewer, PlaceEventCardResponse;
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/address_search_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_tile.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_where_sheet.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import 'event_editor_test_support.dart';

/// 22:30 in Almaty (UTC+5) five days ahead: after the Tea House closes.
DateTime _lateEvening() => DateTime.now()
    .toUtc()
    .add(const Duration(days: 5))
    .copyWith(hour: 17, minute: 30, second: 0, millisecond: 0, microsecond: 0);

/// 12:00 in Almaty five days ahead: the Tea House is open.
DateTime _noon() => DateTime.now()
    .toUtc()
    .add(const Duration(days: 5))
    .copyWith(hour: 7, minute: 0, second: 0, millisecond: 0, microsecond: 0);

/// The [number]th event at a place: 12 of 20 people go.
PlaceEventCardResponse _placeEvent(int number) => PlaceEventCardResponse(
  eventId: 'event-$number',
  state: 'published',
  title: 'Hike $number',
  startAt: DateTime.now().toUtc().add(Duration(days: number)),
  locationLabel: 'Kok-Zhailau',
  capacity: 20,
  joinedCount: 11,
  isFull: false,
  viewer: const EventCardViewer(isSaved: false),
);

class _Opened {
  _Opened(this.shell, this.picked);

  final ClientTestRouter shell;

  /// What the page handed back; null while it is open or when it closed
  /// without a choice.
  final ValueNotifier<DraftLocation?> picked;
}

Future<_Opened> _openPicker(
  WidgetTester tester, {
  ClientViewer viewer = member,
  String? categoryId,
  DateTime? startAt,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  void Function(FakeEventPlaceRemoteDataSource places)? seed,
  Future<void> Function()? beforePump,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(sl<FakeEventPlaceRemoteDataSource>());
  await beforePump?.call();
  final shell = await pumpClientRoutes(
    tester,
    routes: editorTestRoutes,
    path: '/base',
    locale: locale,
    size: size,
    textScale: textScale,
  );
  final picked = ValueNotifier<DraftLocation?>(null);
  unawaited(
    shell.root
        .push<DraftLocation>(
          EventPlacePickerRoute(
            categoryId: categoryId,
            startAt: startAt,
            endAt: startAt?.add(const Duration(hours: 2)),
          ),
        )
        .then((value) => picked.value = value),
  );
  await settleClient(tester);
  return _Opened(shell, picked);
}

/// Types into the search field with the pause the bloc waits for.
Future<void> _typeSearch(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(
    find.descendant(of: field, matching: find.byType(EditableText)),
    text,
  );
  await tester.pump(const Duration(milliseconds: 500));
  await settleClient(tester);
}

void main() {
  group('the catalog (BRQ-04 S7.1, S7.2, R13, R14)', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('lists the places grouped Nature and Venues in '
          '${locale.languageCode}', (tester) async {
        await _openPicker(tester, locale: locale);
        final l10n = await l10nFor(locale);
        expect(find.text(l10n.eventPlaceGroupNature), findsOneWidget);
        expect(find.text(l10n.eventPlaceGroupVenues), findsOneWidget);
        expect(find.text('Kok-Zhailau'), findsOneWidget);
        expect(find.text('Tea House'), findsOneWidget);
        expect(find.text(l10n.eventPlaceEnterAddress), findsOneWidget);
      });
    }

    testWidgets('a nature place shows its access rule, a venue its hours; '
        'both the number of meetups and when the hours were checked', (
      tester,
    ) async {
      await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      expect(find.textContaining(l10n.eventPlacePassRequired), findsWidgets);
      expect(find.textContaining('10:00–22:00'), findsWidgets);
      expect(find.text(l10n.eventPlaceMeetupsHere(3)), findsNWidgets(2));
      expect(find.textContaining('As of'), findsWidgets);
    });

    testWidgets('the texts never say verified or safe (BRQ-04 R14)', (
      tester,
    ) async {
      await _openPicker(tester);
      final forbidden = RegExp('verified|safe|checked', caseSensitive: false);
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        expect(forbidden.hasMatch(text.data ?? ''), isFalse, reason: text.data);
      }
    });

    testWidgets('the category of the event is selected from the start and '
        '"All" lists every place', (tester) async {
      await _openPicker(tester, categoryId: 'cat-food');
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text('Kok-Zhailau'), findsNothing);
      expect(find.text('Tea House'), findsOneWidget);
      await tapAndSettle(tester, find.text(l10n.eventPlaceAllCategories));
      expect(find.text('Kok-Zhailau'), findsOneWidget);
    });

    testWidgets('a name search narrows the list after a pause', (tester) async {
      await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      await _typeSearch(tester, find.byType(KezinSearchBar), 'tea');
      expect(find.text('Tea House'), findsOneWidget);
      expect(find.text('Kok-Zhailau'), findsNothing);
      await _typeSearch(tester, find.byType(KezinSearchBar), 'nothing like it');
      expect(find.text(l10n.eventPlaceEmptyTitle), findsOneWidget);
      expect(
        buttonLabelled(l10n.eventPlaceEnterAddress),
        findsOneWidget,
        reason: '"Enter address" stays one tap away',
      );
    });
  });

  group('the catalog failing (BRQ-04 A21)', () {
    testWidgets('offline: the error keeps "Enter address" and Retry', (
      tester,
    ) async {
      await _openPicker(
        tester,
        beforePump: () async => FakeCallControl.instance.failNextOffline(
          FakeEventPlaceRemoteDataSource.listPlacesOp,
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlaceCatalogErrorTitle), findsOneWidget);
      expect(find.text('Kok-Zhailau'), findsNothing);
      expect(buttonLabelled(l10n.eventPlaceEnterAddress), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceRetry));
      expect(find.text('Kok-Zhailau'), findsOneWidget);
    });

    testWidgets('"Enter address" in the error opens the address entry', (
      tester,
    ) async {
      await _openPicker(
        tester,
        beforePump: () async => FakeCallControl.instance.failNext(
          FakeEventPlaceRemoteDataSource.listPlacesOp,
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceEnterAddress));
      expect(find.byType(AddressSearchView), findsOneWidget);
    });
  });

  group('every popular place, from "All" of the feed (BRQ-03 S1 step 6)', () {
    Future<ClientTestRouter> openPlaces(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      final shell = await pumpClientRoutes(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(shell.root.pushPath(ClientEventsPaths.popularPlaces));
      await settleClient(tester);
      return shell;
    }

    testWidgets('lists the whole catalog without "Enter address"; a tap '
        'opens the page of the place', (tester) async {
      await openPlaces(tester);
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlacePopularTitle), findsOneWidget);
      expect(find.text('Kok-Zhailau'), findsOneWidget);
      expect(find.text('Tea House'), findsOneWidget);
      expect(find.text(l10n.eventPlaceEnterAddress), findsNothing);

      await tapAndSettle(tester, find.text('Kok-Zhailau'));
      expect(buttonLabelled(l10n.eventPlaceCreateHere), findsOneWidget);
      expect(buttonLabelled(l10n.eventPlaceChoose), findsNothing);
    });

    testWidgets('a search never points to an address', (tester) async {
      await openPlaces(tester);
      final l10n = await l10nFor(const Locale('en'));
      await _typeSearch(tester, find.byType(KezinSearchBar), 'tea');
      expect(find.text(l10n.eventPlaceFound(1)), findsOneWidget);
      expect(find.text(l10n.eventPlaceNotInCatalog), findsNothing);
      await _typeSearch(tester, find.byType(KezinSearchBar), 'nothing like it');
      expect(
        find.text(l10n.eventPlaceBrowseEmptyDescription),
        findsOneWidget,
      );
    });
  });

  group('place details (BRQ-04 S7.3, S7.4, AC16)', () {
    Future<_Opened> openDetails(
      WidgetTester tester, {
      DateTime? startAt,
      String place = 'Kok-Zhailau',
      void Function(FakeEventPlaceRemoteDataSource places)? seed,
    }) async {
      final opened = await _openPicker(tester, startAt: startAt, seed: seed);
      await tapAndSettle(tester, find.text(place));
      return opened;
    }

    testWidgets('show the description, the weekly hours, how to get there '
        'and tips', (tester) async {
      await openDetails(tester, place: 'Tea House');
      final l10n = await l10nFor(const Locale('en'));
      expect(find.byType(PlaceDetailView), findsOneWidget);
      expect(find.text(l10n.eventPlaceWeeklyHours), findsOneWidget);
      expect(find.text(l10n.eventPlaceHowToGet), findsOneWidget);
      expect(find.text('Take bus 12.'), findsOneWidget);
      expect(find.text(l10n.eventPlaceTips), findsOneWidget);
    });

    testWidgets('"Choose this place" fills the Event Location with the '
        'place, its address and its map point (AC16)', (tester) async {
      final opened = await openDetails(tester);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceChoose));
      final picked = opened.picked.value;
      expect(picked?.placeId, 'place-kz');
      expect(picked?.placeName, 'Kok-Zhailau');
      expect(picked?.address, 'Almaty, Kok-Zhailau');
      expect(picked?.hasPoint, isTrue);
      expect(find.byType(PlaceDetailView), findsNothing);
    });

    testWidgets('going back from the details changes nothing', (tester) async {
      final opened = await openDetails(tester);
      final l10n = await l10nFor(const Locale('en'));
      expect(find.byType(PlaceDetailView), findsOneWidget);
      await opened.shell.root.maybePop();
      await settleClient(tester);
      expect(find.byType(PlaceDetailView), findsNothing);
      expect(opened.picked.value, isNull);
      expect(find.text(l10n.eventPlaceTitle), findsOneWidget);
    });

    testWidgets('a place that is open at the event time shows no warning', (
      tester,
    ) async {
      await openDetails(tester, startAt: _noon(), place: 'Tea House');
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlaceClosedAtTime), findsNothing);
    });

    testWidgets('a venue closed at the event time warns with its hours and '
        'still lets the Organizer choose it (A19, AC17)', (tester) async {
      final opened = await openDetails(
        tester,
        startAt: _lateEvening(),
        place: 'Tea House',
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlaceClosedAtTime), findsOneWidget);
      expect(find.textContaining('10:00–22:00'), findsWidgets);
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceChoose));
      expect(opened.picked.value?.placeId, 'place-tea');
    });

    testWidgets('a nature place closed for the season warns the same way', (
      tester,
    ) async {
      await openDetails(
        tester,
        startAt: _noon(),
        seed: (places) {
          final first = places.places.first;
          places.places[0] = FakeCatalogPlace(
            id: first.id,
            name: first.name,
            isNature: true,
            address: first.address,
            closedForSeason: true,
          );
        },
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlaceClosedAtTime), findsOneWidget);
      expect(buttonLabelled(l10n.eventPlaceChoose), findsOneWidget);
    });

    testWidgets('a place that did not load shows an error with Retry that '
        'loads on its own button', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      final shell = await pumpClientRoutes(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      FakeCallControl.instance.failNextOffline(
        FakeEventPlaceRemoteDataSource.getPlaceOp,
      );
      unawaited(
        shell.root.push<DraftLocation>(
          EventPlaceDetailRoute(placeId: 'place-kz'),
        ),
      );
      await settleClient(tester);
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlaceErrorTitle), findsOneWidget);
      expect(find.byType(PlaceDetailView), findsNothing);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventPlaceRetry),
        operation: FakeEventPlaceRemoteDataSource.getPlaceOp,
      );
      expect(find.byType(PlaceDetailView), findsOneWidget);
    });
  });

  group('the place page of the feed (BRQ-03 A12, AC13)', () {
    Future<ClientTestRouter> openPage(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      bool failFirst = false,
      void Function(FakeEventPlaceRemoteDataSource places)? seed,
    }) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      seed?.call(sl<FakeEventPlaceRemoteDataSource>());
      if (failFirst) {
        FakeCallControl.instance.failNextOffline(
          FakeEventPlaceRemoteDataSource.getPlaceOp,
        );
      }
      final shell = await pumpClientRoutes(
        tester,
        routes: editorTestRoutes,
        path: '/base',
        locale: locale,
      );
      unawaited(shell.root.push(PlacePageRoute(placeId: 'place-kz')));
      await settleClient(tester);
      return shell;
    }

    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('"Create an event here" opens the form with the place in '
          '${locale.languageCode}', (tester) async {
        await openPage(tester, locale: locale);
        final l10n = await l10nFor(locale);
        expect(find.byType(PlaceDetailView), findsOneWidget);
        expect(find.text('Kok-Zhailau'), findsOneWidget);
        expect(buttonLabelled(l10n.eventPlaceChoose), findsNothing);
        await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceCreateHere));
        expect(find.byType(EventEditorView), findsOneWidget);
        expect(find.textContaining('Kok-Zhailau'), findsWidgets);
      });
    }

    testWidgets('a place that did not load can be retried', (tester) async {
      await openPage(tester, failFirst: true);
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventPlacePageErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceRetry));
      expect(find.byType(PlaceDetailView), findsOneWidget);
    });

    group('«Ближайшие встречи здесь» (BRQ-04 R24)', () {
      void seedEvents(FakeEventPlaceRemoteDataSource places, int count) =>
          places.eventsAtPlace['place-kz'] = [
            for (var i = 1; i <= count; i++) _placeEvent(i),
          ];

      Future<void> scrollToEnd(WidgetTester tester) async {
        final scroll = find
            .descendant(
              of: find.byType(PlaceDetailView),
              matching: find.byType(SingleChildScrollView),
            )
            .first;
        await tester.fling(scroll, const Offset(0, -20000), 8000);
        await settleClient(tester);
      }

      for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
        testWidgets('lists the events with their number in '
            '${locale.languageCode} (AC31)', (tester) async {
          await openPage(
            tester,
            locale: locale,
            seed: (places) => seedEvents(places, 2),
          );
          final l10n = await l10nFor(locale);
          expect(find.text(l10n.eventPlaceEventsTitle), findsOneWidget);
          expect(find.text(l10n.eventPlaceUpcoming(2)), findsOneWidget);
          expect(find.byType(KezinEventCard), findsNWidgets(2));
          expect(find.text('Hike 1'), findsOneWidget);
          expect(find.text(l10n.eventPageSeatsLeft(8)), findsNWidgets(2));
        });
      }

      testWidgets('a tap on a card opens the event page (AC31)', (
        tester,
      ) async {
        final shell = await openPage(
          tester,
          seed: (places) => seedEvents(places, 1),
        );
        await scrollToEnd(tester);
        await tapAndSettle(tester, find.text('Hike 1'));
        expect(
          shell.pushedPaths.last,
          ClientEventsPaths.eventPageOf('event-1'),
        );
      });

      testWidgets('Save goes to the server; a failure puts it back with a '
          'message', (tester) async {
        await openPage(tester, seed: (places) => seedEvents(places, 1));
        final l10n = await l10nFor(const Locale('en'));
        await scrollToEnd(tester);
        KezinEventCard card() =>
            tester.widget<KezinEventCard>(find.byType(KezinEventCard));
        await tapAndSettle(tester, find.byType(KezinToggleIconButton));
        expect(card().saved, isTrue);

        FakeCallControl.instance.failNextOffline(FakeEventSaver.saveOp);
        await tapAndSettle(tester, find.byType(KezinToggleIconButton));
        expect(card().saved, isTrue);
        expect(find.text(l10n.eventSaveFailedRemove), findsOneWidget);
      });

      testWidgets('the next page loads at the end of the page', (tester) async {
        await openPage(tester, seed: (places) => seedEvents(places, 21));
        expect(find.byType(KezinEventCard), findsNWidgets(20));
        await scrollToEnd(tester);
        expect(find.byType(KezinEventCard), findsNWidgets(21));
      });

      testWidgets('a place without events has no section (AC32)', (
        tester,
      ) async {
        await openPage(tester);
        final l10n = await l10nFor(const Locale('en'));
        expect(find.byType(PlaceDetailView), findsOneWidget);
        expect(find.text(l10n.eventPlaceEventsTitle), findsNothing);
      });

      testWidgets('a list that fails leaves the page working without the '
          'section (AC32)', (tester) async {
        await openPage(
          tester,
          seed: (places) {
            seedEvents(places, 2);
            FakeCallControl.instance.failNextOffline(
              FakeEventPlaceRemoteDataSource.listPlaceEventsOp,
            );
          },
        );
        final l10n = await l10nFor(const Locale('en'));
        expect(find.text('Take bus 12.'), findsOneWidget);
        expect(find.text(l10n.eventPlaceEventsTitle), findsNothing);
        await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceCreateHere));
        expect(find.byType(EventEditorView), findsOneWidget);
      });

      testWidgets('the events load after a place that had to be retried', (
        tester,
      ) async {
        await openPage(
          tester,
          failFirst: true,
          seed: (places) => seedEvents(places, 1),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceRetry));
        expect(find.byType(KezinEventCard), findsOneWidget);
      });

      testWidgets('the place details of the event form never ask for them '
          '(AC31)', (tester) async {
        await _openPicker(tester, seed: (places) => seedEvents(places, 2));
        await tapAndSettle(tester, find.text('Kok-Zhailau'));
        final l10n = await l10nFor(const Locale('en'));
        expect(find.byType(PlaceDetailView), findsOneWidget);
        expect(find.text(l10n.eventPlaceEventsTitle), findsNothing);
        expect(
          FakeCallControl.instance.calls(
            FakeEventPlaceRemoteDataSource.listPlaceEventsOp,
          ),
          0,
        );
      });
    });
  });

  group('the address entry (BRQ-04 S7.5, R6; BRQ-14 AC9)', () {
    testWidgets('three characters search; the result hands back the address '
        'with its map point and no place', (tester) async {
      final opened = await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventPlaceEnterAddress));
      await _typeSearch(
        tester,
        fieldLabelled(l10n.eventPlaceAddressLabel),
        'Ab',
      );
      expect(
        FakeCallControl.instance.calls(
          FakeEventPlaceRemoteDataSource.searchAddressesOp,
        ),
        0,
        reason: 'under 3 characters nothing is searched',
      );
      await _typeSearch(
        tester,
        fieldLabelled(l10n.eventPlaceAddressLabel),
        'Abay',
      );
      await tapAndSettle(tester, find.text('Abay Avenue 10'));
      final picked = opened.picked.value;
      expect(picked?.address, 'Abay Avenue 10, Almaty');
      expect(picked?.placeId, isNull);
      expect(picked?.hasPoint, isTrue);
    });

    testWidgets('no result says so', (tester) async {
      await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventPlaceEnterAddress));
      await _typeSearch(
        tester,
        fieldLabelled(l10n.eventPlaceAddressLabel),
        'Zzzzz',
      );
      expect(find.text(l10n.eventPlaceAddressNoResults), findsOneWidget);
    });

    testWidgets('when the search is unavailable the typed address can still '
        'be used, without a map point (BRQ-14 AC9)', (tester) async {
      final opened = await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventPlaceEnterAddress));
      FakeCallControl.instance.failNextOffline(
        FakeEventPlaceRemoteDataSource.searchAddressesOp,
      );
      await _typeSearch(
        tester,
        fieldLabelled(l10n.eventPlaceAddressLabel),
        'Somewhere 5',
      );
      expect(find.text(l10n.eventPlaceAddressUnavailableTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceUseTyped));
      final picked = opened.picked.value;
      expect(picked?.address, 'Somewhere 5');
      expect(picked?.hasPoint, isFalse);
    });

    testWidgets('closing the address entry returns to the catalog', (
      tester,
    ) async {
      final opened = await _openPicker(tester);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceEnterAddress));
      expect(find.byType(AddressSearchView), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorCancel));
      expect(find.byType(AddressSearchView), findsNothing);
      expect(find.text('Kok-Zhailau'), findsOneWidget);
      expect(opened.picked.value, isNull);
    });

    testWidgets('closing the picker without a choice hands back nothing', (
      tester,
    ) async {
      final opened = await _openPicker(tester);
      await opened.shell.root.maybePop();
      await settleClient(tester);
      expect(opened.picked.value, isNull);
      expect(find.byType(AddressSearchView), findsNothing);
    });
  });

  group('in the «Где» sheet (BRQ-04 S7.4, S7.5, R6, A19, AC16, AC17)', () {
    Future<void> openWhere(
      WidgetTester tester,
      ClientEventsLocalizations l10n, {
      bool filled = false,
    }) => tapAndSettle(
      tester,
      find.bySemanticsLabel(
        filled
            ? l10n.eventEditorEditBlock(l10n.eventEditorSectionWhere)
            : l10n.eventEditorAddBlock(l10n.eventEditorSectionWhere),
      ),
    );

    testWidgets('a place picked in the catalog fills the Event Location', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));
      await openWhere(tester, l10n);
      expect(find.text(l10n.eventEditorWhereHint), findsOneWidget);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorWherePopular));
      await tapAndSettle(tester, find.text('Kok-Zhailau'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventPlaceChoose));

      expect(find.byType(EventEditorWhereSheet), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorWhereChange), findsOneWidget);
      expect(find.byType(PlaceTile), findsOneWidget);
      expect((await keptDraft())?.location?.placeId, 'place-kz');

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorDone));
      expect(find.byType(EventEditorWhereSheet), findsNothing);
      expect(find.textContaining('Kok-Zhailau · '), findsOneWidget);
    });

    testWidgets('«Ввести адрес» opens the address search', (tester) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));
      await openWhere(tester, l10n);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorWhereAddress));

      expect(find.byType(AddressSearchView), findsOneWidget);
      expect(find.text(l10n.eventPlaceAddressTitle), findsOneWidget);
    });

    testWidgets('«Готово» without a place keeps the sheet and says what is '
        'missing (A2)', (tester) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));
      await openWhere(tester, l10n);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorDone));

      expect(find.byType(EventEditorWhereSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorWhere), findsWidgets);
    });

    testWidgets('"Create an event here" fills the location of an empty '
        'editor', (tester) async {
      await pumpEditor(tester, viewer: member, query: '?placeId=place-tea');
      expect(find.byType(EventEditorView), findsOneWidget);
      expect(find.textContaining('Tea House · '), findsOneWidget);
    });

    testWidgets('"Create an event here" fills the location after "New '
        'event" too', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?placeId=place-tea',
        draft: readyDraft(),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorNewEvent));
      expect(find.textContaining('Tea House · '), findsOneWidget);
    });

    testWidgets('the Meeting Point is one optional text, separate from the '
        'Event Location (R6, AC30)', (tester) async {
      await pumpEditor(tester, viewer: member, draft: readyDraft());
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await openWhere(tester, l10n, filled: true);

      await typeInto(
        tester,
        l10n.eventEditorMeetingPointLabel,
        'Car park at Medeu, 09:40',
      );
      var draft = await keptDraft();
      expect(draft?.meetingPoint?.address, 'Car park at Medeu, 09:40');
      expect(draft?.location?.placeId, 'place-kz');

      await typeInto(tester, l10n.eventEditorMeetingPointLabel, '');
      draft = await keptDraft();
      expect(draft?.meetingPoint, isNull);
    });

    testWidgets('a typed address without a map point is flagged and blocks '
        'Publish until a point exists (BRQ-14 AC9)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft().copyWith(
          location: const DraftLocation(address: 'Somewhere 5'),
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(find.text(l10n.eventEditorErrorPointMissing), findsOneWidget);
      expect(serverEvents.created, isEmpty);

      await tapAndSettle(tester, find.text(l10n.eventEditorAdd).first);
      expect(find.text(l10n.eventEditorLocationNoPoint), findsOneWidget);
    });

    testWidgets('a catalog place closed at the event time warns in the sheet '
        'and Publish still works (A19, AC17)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft:
            readyDraft(
              visibility: DraftVisibility.private,
              startAt: _lateEvening(),
              endAt: _lateEvening().add(const Duration(hours: 1)),
            ).copyWith(
              location: const DraftLocation(
                address: 'Abay Avenue 10, Almaty',
                placeId: 'place-tea',
                placeName: 'Tea House',
                latitude: 43.24,
                longitude: 76.94,
              ),
            ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await openWhere(tester, l10n, filled: true);
      expect(find.text(l10n.eventPlaceClosedAtTime), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorDone));

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(serverEvents.created, hasLength(1));
    });

    testWidgets('a place open at the event time shows no warning', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(startAt: _noon()).copyWith(
          location: const DraftLocation(
            address: 'Abay Avenue 10, Almaty',
            placeId: 'place-tea',
            placeName: 'Tea House',
            latitude: 43.24,
            longitude: 76.94,
          ),
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await openWhere(tester, l10n, filled: true);
      expect(find.text(l10n.eventPlaceClosedAtTime), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('the catalog with long place texts', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      sl<FakeEventPlaceRemoteDataSource>().places.add(
        FakeCatalogPlace(
          id: 'place-long',
          name: 'Қазақстандағы ең үлкен және ең әдемі табиғи саябақтардың бірі',
          isNature: true,
          address: 'Алматы облысы, Іле Алатауы ұлттық паркі, Түрген шатқалы',
          district: 'Қарасай ауданы',
          kindLabel: 'Ұлттық саябақ',
          description: 'Өте ұзын сипаттама ' * 10,
          passRequired: true,
        ),
      );
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(shell.root.push<DraftLocation>(EventPlacePickerRoute()));
      await settleClient(tester);
      expect(find.byType(KezinLocationCard), findsWidgets);
    });

    testClientLayouts('the place details', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(
        shell.root.push<DraftLocation>(
          EventPlaceDetailRoute(placeId: 'place-tea', startAt: _lateEvening()),
        ),
      );
      await settleClient(tester);
      expect(find.byType(PlaceDetailView), findsOneWidget);
    });

    testClientLayouts('the place page with its events', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      sl<FakeEventPlaceRemoteDataSource>().eventsAtPlace['place-kz'] = [
        _placeEvent(1),
        _placeEvent(2),
      ];
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(shell.root.push(PlacePageRoute(placeId: 'place-kz')));
      await settleClient(tester);
      expect(find.byType(KezinEventCard), findsNWidgets(2));
    });

    testClientLayouts('the address entry', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(
        shell.root.push<DraftLocation>(
          const EventAddressSearchRoute(),
        ),
      );
      await settleClient(tester);
      expect(find.byType(AddressSearchView), findsOneWidget);
    });
  });
}
