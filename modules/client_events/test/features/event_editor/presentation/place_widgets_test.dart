import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_categories_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/search_event_addresses_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/address_search_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_list_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_tile.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/place_fixtures.dart';

class _MockList extends Mock implements ListEventPlacesUseCase {}

class _MockCategories extends Mock implements ListEventCategoriesUseCase {}

class _MockSearch extends Mock implements SearchEventAddressesUseCase {}

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(const ListEventPlacesParams()));

  Widget app(Widget child, {String locale = 'en'}) => MaterialApp(
    locale: Locale(locale),
    theme: KezinTheme.light(),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      ClientEventsLocalizations.delegate,
      DesignSystemLocalizations.delegate,
      SharedLocalizations.delegate,
    ],
    supportedLocales: ClientEventsLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(child, locale: locale));
    await tester.pump();
  }

  group('PlaceTile (BRQ-04 S7.2)', () {
    testWidgets('a nature place shows its details and the access rule', (
      tester,
    ) async {
      var taps = 0;
      await pump(tester, PlaceTile(place: nature(), onTap: () => taps++));

      expect(find.text('Kok-Zhailau'), findsOneWidget);
      expect(find.text('Mountain'), findsOneWidget);
      expect(find.text('Medeu · Almaty, Kok-Zhailau'), findsOneWidget);
      expect(
        find.textContaining('May to October · Free entry · Pass required'),
        findsOneWidget,
      );
      expect(find.text('A plateau above the city.'), findsOneWidget);
      expect(find.text('3 meetups here'), findsOneWidget);
      expect(find.textContaining('As of'), findsOneWidget);

      await tester.tap(find.text('Kok-Zhailau'));
      expect(taps, 1);
    });

    testWidgets('a venue shows the hours of the date, 24:00 as 00:00', (
      tester,
    ) async {
      await pump(tester, PlaceTile(place: venue(), onTap: () {}));

      expect(find.textContaining('Open 10:00–00:00'), findsOneWidget);
      expect(find.text('No meetups yet'), findsOneWidget);
    });

    testWidgets('a closed day says so', (tester) async {
      await pump(
        tester,
        PlaceTile(
          place: const PlaceSummary(
            id: 'v-2',
            name: 'Studio',
            isNature: false,
            addressText: 'Abay 1',
            hours: PlaceDayHours(isClosed: true),
          ),
          onTap: () {},
        ),
      );

      expect(find.text('Closed on this date'), findsOneWidget);
    });

    testWidgets('no hours and no access rule say so', (tester) async {
      await pump(
        tester,
        PlaceTile(
          place: const PlaceSummary(
            id: 'v-3',
            name: 'Hall',
            isNature: false,
            addressText: 'Abay 2',
          ),
          onTap: () {},
        ),
      );

      expect(find.text('Hours not specified'), findsOneWidget);
    });
  });

  testWidgets('a venue names the event date its hours are for (S7.2)', (
    tester,
  ) async {
    await pump(
      tester,
      // 01:00 on Sunday, 6 December in Almaty.
      PlaceTile(place: venue(), eventAt: DateTime.utc(2026, 12, 5, 20)),
    );

    expect(
      find.textContaining('Sun, Dec 6 · Open 10:00–00:00'),
      findsOneWidget,
    );
  });

  group('PlaceListView', () {
    late _MockList list;
    late _MockCategories categories;

    const food = CatalogCategory(
      id: 'c-1',
      slug: 'food',
      name: 'Food',
      position: 1,
    );
    const hikes = CatalogCategory(
      id: 'c-2',
      slug: 'hikes',
      name: 'Hikes',
      position: 0,
    );

    setUp(() {
      list = _MockList();
      categories = _MockCategories();
      when(
        () => categories(any()),
      ).thenAnswer((_) async => const Right([hikes, food]));
    });

    Future<PlaceListBloc> pumpList(
      WidgetTester tester, {
      String? categoryId = 'c-1',
      List<PlaceSummary>? opened,
    }) async {
      final bloc = PlaceListBloc(
        ListEventPlacesParams(categoryId: categoryId),
        list,
        categories,
      );
      addTearDown(bloc.close);
      await pump(
        tester,
        BlocProvider.value(
          value: bloc
            ..add(const PlaceListEvent.started())
            ..add(const PlaceListEvent.categoriesRequested('en')),
          child: PlaceListView(onOpen: (place) => opened?.add(place)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      return bloc;
    }

    KezinChoiceChip chip(WidgetTester tester, String label) =>
        tester.widget(find.widgetWithText(KezinChoiceChip, label));

    testWidgets('groups the places Nature and Venues', (tester) async {
      when(() => list(any())).thenAnswer(
        (_) async => Right([venue(), nature()]),
      );
      final opened = <PlaceSummary>[];
      await pumpList(tester, opened: opened);

      expect(find.text('Nature'), findsOneWidget);
      expect(find.text('Mountains, trails, parks, lakes'), findsOneWidget);
      expect(find.text('Venues'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Nature')).dy,
        lessThan(tester.getTopLeft(find.text('Venues')).dy),
      );

      await tester.tap(find.text('Tea House'));
      expect(opened, [venue()]);
    });

    testWidgets('the event category comes first and is selected; "All" '
        'lists every place', (tester) async {
      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      final bloc = await pumpList(tester);

      expect(chip(tester, 'Food').selected, isTrue);
      expect(chip(tester, 'All').selected, isFalse);
      expect(
        tester.getTopLeft(find.text('Food')).dx,
        lessThan(tester.getTopLeft(find.text('Hikes')).dx),
      );

      await tester.tap(find.text('All'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(bloc.state.categoryId, isNull);
      expect(chip(tester, 'All').selected, isTrue);
    });

    testWidgets('without an event category "All" is selected', (
      tester,
    ) async {
      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      await pumpList(tester, categoryId: null);

      expect(chip(tester, 'All').selected, isTrue);
      expect(find.text('Hikes'), findsOneWidget);
    });

    testWidgets('categories that did not load keep the active filter '
        'visible', (tester) async {
      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      when(() => categories(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      await pumpList(tester);

      expect(chip(tester, 'Fits my category').selected, isTrue);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('a name search shows one list, how many were found and the '
        'way to an address', (tester) async {
      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      await pumpList(tester);

      await tester.enterText(find.byType(EditableText), 'kok');
      await tester.pump(PlaceListBloc.debounce);
      await tester.pump();

      expect(find.text('1 place found'), findsOneWidget);
      expect(find.text('Nature'), findsNothing);
      expect(find.textContaining('Tap “Enter address”'), findsOneWidget);
    });

    testWidgets('no places in the category points to "All"', (tester) async {
      when(() => list(any())).thenAnswer((_) async => const Right([]));
      await pumpList(tester);

      expect(find.text('No places found'), findsOneWidget);
      expect(
        find.text('Choose “All” or enter an address.'),
        findsOneWidget,
      );
    });

    testWidgets('a failing catalog offers Retry, without search and chips '
        '(A21)', (tester) async {
      when(() => list(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      await pumpList(tester);

      expect(find.text('The place catalog did not load'), findsOneWidget);
      expect(find.byType(KezinChoiceChip), findsNothing);
      expect(
        tester.widget<KezinSearchBar>(find.byType(KezinSearchBar)).enabled,
        isFalse,
      );

      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      await tester.tap(find.text('Try again'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Kok-Zhailau'), findsOneWidget);
    });
  });

  group('AddressSearchView', () {
    late _MockSearch search;

    setUp(() => search = _MockSearch());

    Future<List<DraftLocation>> pumpSearch(WidgetTester tester) async {
      final picked = <DraftLocation>[];
      final bloc = AddressSearchBloc(search);
      addTearDown(bloc.close);
      await pump(
        tester,
        BlocProvider.value(
          value: bloc,
          child: AddressSearchView(onPicked: picked.add),
        ),
      );
      return picked;
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    testWidgets('a found address sets the location with its map point', (
      tester,
    ) async {
      when(() => search('abay')).thenAnswer(
        (_) async => const Right([
          AddressSuggestion(
            label: 'Abay 10',
            text: 'Abay 10, Almaty',
            latitude: 43.2,
            longitude: 76.9,
          ),
        ]),
      );
      final picked = await pumpSearch(tester);

      await type(tester, 'abay');
      await tester.tap(find.text('Abay 10'));

      expect(picked, [
        const DraftLocation(
          address: 'Abay 10, Almaty',
          latitude: 43.2,
          longitude: 76.9,
        ),
      ]);
    });

    testWidgets('no match says so', (tester) async {
      when(() => search(any())).thenAnswer((_) async => const Right([]));
      await pumpSearch(tester);

      await type(tester, 'zzzz');

      expect(find.text('No addresses found'), findsOneWidget);
    });

    testWidgets('an unavailable search lets the typed address be saved', (
      tester,
    ) async {
      when(() => search(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final picked = await pumpSearch(tester);

      await type(tester, 'Abay 10');
      expect(find.text('Address search is unavailable'), findsOneWidget);
      await tester.tap(find.text('Use this address'));

      expect(picked, [const DraftLocation(address: 'Abay 10')]);
    });
  });

  group('PlaceDetailView (BRQ-04 S7.3)', () {
    Widget view({
      PlaceDetails? place,
      VoidCallback? onAction,
      VoidCallback? onBack,
    }) => PlaceDetailView(
      place: place ?? details(),
      actionLabel: 'Choose this place',
      onAction: onAction ?? () {},
      onBack: onBack ?? () {},
    );

    testWidgets('shows the details and chooses the place', (tester) async {
      var chosen = 0;
      await pump(
        tester,
        view(onAction: () => chosen++),
      );

      expect(find.text('Long description.'), findsOneWidget);
      expect(find.text('Take bus 12.'), findsOneWidget);
      expect(find.text('Bring water.'), findsOneWidget);
      // Days with the same hours share a row.
      expect(find.text('Monday'), findsOneWidget);
      expect(find.text('09:00–18:00'), findsOneWidget);
      expect(find.text('Tue – Sun'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
      // The access rules of a nature place, one per row (R14: as of a date).
      expect(find.text('Access rules'), findsOneWidget);
      expect(find.text('As of Nov 12, 2026'), findsOneWidget);
      expect(find.text('May to October'), findsOneWidget);
      expect(find.text('Free entry'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
      expect(find.text('Medeu · Almaty, Kok-Zhailau'), findsOneWidget);
      expect(find.text('3 meetups'), findsOneWidget);
      // The directions carry the route button and no map (BRQ-14 S3).
      expect(find.text('Route'), findsOneWidget);
      expect(find.text('The place is closed at this time'), findsNothing);

      await tester.tap(find.text('Choose this place'));
      expect(chosen, 1);
    });

    testWidgets('a closed place shows the warning', (tester) async {
      await pump(
        tester,
        view(
          place: details().copyWithSummary(nature(availability: 'closed')),
        ),
      );

      expect(find.text('The place is closed at this time'), findsOneWidget);
    });

    testWidgets('speaks Russian', (tester) async {
      await pump(tester, view(), locale: 'ru');

      expect(find.text('Правила доступа'), findsOneWidget);
      expect(find.text('Вт – Вс'), findsOneWidget);
    });

    testWidgets('Back over the photo leaves the page', (tester) async {
      var left = 0;
      await pump(tester, view(onBack: () => left++));

      await tester.tap(find.byType(KezinIconButton).first);
      expect(left, 1);
    });

    testWidgets('a place with no hours and no rules says so', (tester) async {
      await pump(
        tester,
        view(
          place: const PlaceDetails(
            summary: PlaceSummary(
              id: 'v-2',
              name: 'Studio',
              isNature: false,
              addressText: 'Abay 12',
            ),
          ),
        ),
      );

      expect(find.text('Hours not specified'), findsOneWidget);
      expect(find.text('No meetups yet'), findsOneWidget);
      expect(find.text('How to get there'), findsNothing);
    });

    testWidgets('the photos show the kind and the position', (tester) async {
      await pump(
        tester,
        view(
          place: PlaceDetails(
            summary: nature(),
            photos: const [
              PlacePhoto(url: '/media/1.jpg'),
              PlacePhoto(url: '/media/2.jpg'),
            ],
          ),
        ),
      );
      expect(find.text('Mountain'), findsOneWidget);
      expect(find.text('1 of 2'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
    });
  });
}
