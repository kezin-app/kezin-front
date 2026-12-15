import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/load_feed_mode_use_case.dart';
import 'package:client_feed/src/common/feed_mode/domain/usecases/set_feed_mode_use_case.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/usecases/count_feed_matches_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filter_options_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/save_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/usecases/accept_near_you_explanation_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/name_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/open_location_settings_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/read_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/resolve_near_you_use_case.dart';
import 'package:client_feed/src/common/location/domain/usecases/save_near_you_district_use_case.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/popular_places/domain/usecases/load_popular_places_use_case.dart';
import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remember_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remove_recent_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/search_events_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/set_feed_event_saved_use_case.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_body.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_category_chips.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_refresh_gap.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_entry.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/feed_fixtures.dart';

class _MockSetSaved extends Mock implements SetFeedEventSavedUseCase {}

class _MockUseCase extends Mock implements LoadFeedUseCase {}

class _MockLoadMode extends Mock implements LoadFeedModeUseCase {}

class _MockSetMode extends Mock implements SetFeedModeUseCase {}

class _MockLoadFilters extends Mock implements LoadFeedFiltersUseCase {}

class _MockSaveFilters extends Mock implements SaveFeedFiltersUseCase {}

class _MockSearch extends Mock implements SearchEventsUseCase {}

class _MockLoadRecents extends Mock implements LoadRecentSearchesUseCase {}

class _MockRemoveRecent extends Mock implements RemoveRecentSearchUseCase {}

class _MockClearRecents extends Mock implements ClearRecentSearchesUseCase {}

class _MockRemember extends Mock implements RememberSearchUseCase {}

class _MockLoadPlaces extends Mock implements LoadPopularPlacesUseCase {}

class _MockResolveNearYou extends Mock implements ResolveNearYouUseCase {}

class _MockAcceptNearYou extends Mock
    implements AcceptNearYouExplanationUseCase {}

class _MockReadDistrict extends Mock implements ReadNearYouDistrictUseCase {}

class _MockSaveDistrict extends Mock implements SaveNearYouDistrictUseCase {}

class _MockNameDistrict extends Mock implements NameNearYouDistrictUseCase {}

class _MockOpenSettings extends Mock implements OpenLocationSettingsUseCase {}

class _MockCurrentUser extends Mock implements CurrentUserReader {}

class _MockCount extends Mock implements CountFeedMatchesUseCase {}

class _MockLoadOptions extends Mock implements LoadFeedFilterOptionsUseCase {}

/// Words the product never uses (CLAUDE.md rule 4).
final _forbidden = <String, RegExp>{
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

void main() {
  usePackageAssets();

  late _MockUseCase useCase;
  late List<String> events;
  late List<String> organizers;
  late List<String?> created;
  late List<String> openedPlaces;
  late _MockSaveFilters saveFilters;
  var storedFilters = FeedFilters.empty;

  setUpAll(() {
    registerFallbackValue(const LoadFeedParams());
    registerFallbackValue(const NoParams());
    registerFallbackValue(FeedFilters.empty);
    registerFallbackValue(const ResolveNearYouParams(interactive: false));
  });

  setUp(() {
    useCase = _MockUseCase();
    storedFilters = FeedFilters.empty;
    events = [];
    organizers = [];
    created = [];
    openedPlaces = [];
  });

  void answer(int page, Either<Failure, FeedPage> result) =>
      when(() => useCase(LoadFeedParams(page: page))).thenAnswer(
        (_) async => result,
      );

  Future<FeedBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
    bool canCreate = false,
    List<PopularPlace> places = const [],
    bool signedIn = false,
  }) async {
    tester.view.physicalSize = const Size(600, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = FeedBloc(useCase)..add(const FeedEvent.started());
    addTearDown(() => unawaited(bloc.close()));
    final loadMode = _MockLoadMode();
    when(
      () => loadMode(any()),
    ).thenAnswer((_) async => const Right(FeedMode.personalized));
    final modeBloc = FeedModeBloc(loadMode, _MockSetMode())
      ..add(const FeedModeEvent.started());
    addTearDown(() => unawaited(modeBloc.close()));
    final loadFilters = _MockLoadFilters();
    when(
      () => loadFilters(any()),
    ).thenAnswer((_) async => Right(storedFilters));
    saveFilters = _MockSaveFilters();
    when(() => saveFilters(any())).thenAnswer((invocation) async {
      return Right(invocation.positionalArguments.single as FeedFilters);
    });
    final filtersBloc = FeedFiltersBloc(loadFilters, saveFilters)
      ..add(const FeedFiltersEvent.started());
    addTearDown(() => unawaited(filtersBloc.close()));
    final loadOptions = _MockLoadOptions();
    when(() => loadOptions(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    final optionsBloc = FilterOptionsBloc(loadOptions);
    addTearDown(() => unawaited(optionsBloc.close()));
    final loadPlaces = _MockLoadPlaces();
    when(() => loadPlaces(any())).thenAnswer((_) async => Right(places));
    final placesBloc = PopularPlacesBloc(loadPlaces)
      ..add(const PopularPlacesEvent.started());
    addTearDown(() => unawaited(placesBloc.close()));
    final resolve = _MockResolveNearYou();
    when(
      () => resolve(any()),
    ).thenAnswer((_) async => const Right(NearYouIdle()));
    final readDistrict = _MockReadDistrict();
    when(
      () => readDistrict(any()),
    ).thenAnswer((_) async => const Right<Failure, NearYouDistrict?>(null));
    final nearYouBloc = NearYouBloc(
      resolve,
      _MockAcceptNearYou(),
      readDistrict,
      _MockSaveDistrict(),
      _MockOpenSettings(),
      _MockNameDistrict(),
    )..add(const NearYouEvent.started());
    addTearDown(() => unawaited(nearYouBloc.close()));
    final currentUser = _MockCurrentUser();
    when(() => currentUser.userId).thenReturn(signedIn ? 'u1' : null);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CurrentUserReader>.value(value: currentUser),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: placesBloc),
            BlocProvider.value(value: nearYouBloc),
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: modeBloc),
            BlocProvider.value(value: filtersBloc),
            BlocProvider.value(value: optionsBloc),
            BlocProvider(create: (_) => FeedSaveBloc(_MockSetSaved())),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            theme: KezinTheme.light().copyWith(platform: defaultTargetPlatform),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientFeedLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientFeedLocalizations.supportedLocales,
            home: Scaffold(
              body: FeedBody(
                createFilterPanel: () => FilterPanelBloc(_MockCount()),
                createDistrictPicker: () => throw UnimplementedError(),
                onCreateEvent: canCreate ? () => created.add(null) : null,
                onOpenPlace: openedPlaces.add,
                createSearch: () {
                  final loadRecents = _MockLoadRecents();
                  when(
                    () => loadRecents(any()),
                  ).thenAnswer((_) async => const Right(<String>[]));
                  return SearchBloc(
                    _MockSearch(),
                    loadRecents,
                    _MockRemoveRecent(),
                    _MockClearRecents(),
                    _MockRemember(),
                  );
                },
                onOpenEvent: events.add,
                onOpenOrganizer: organizers.add,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return bloc;
  }

  Finder text(String value) => find.text(value);

  List<String> shownTexts(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
      .where((value) => value.isNotEmpty)
      .toList();

  group('cards', () {
    testWidgets('groups cards under their time headers, in order', (
      tester,
    ) async {
      answer(
        1,
        Right(
          feedPage([
            feedCard(),
            feedCard(id: 'e-2'),
            feedCard(id: 'e-3', group: FeedTimeGroup.tomorrow),
            feedCard(id: 'e-4', group: FeedTimeGroup.thisWeekend),
            feedCard(id: 'e-5', group: FeedTimeGroup.later),
          ]),
        ),
      );
      await pump(tester);

      expect(text('Today'), findsOneWidget);
      expect(text('Tomorrow'), findsOneWidget);
      expect(text('This weekend'), findsOneWidget);
      expect(text('Later'), findsOneWidget);
      expect(find.byType(KezinEventCard), findsNWidgets(5));
      expect(
        tester.getTopLeft(text('Today')).dy,
        lessThan(tester.getTopLeft(text('Later')).dy),
      );
    });

    testWidgets('a card shows its values, seats as (joined + 1) of capacity', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);

      expect(text('Sunday hike e-1'), findsOneWidget);
      expect(text('Dec 6 · 08:00'), findsOneWidget);
      expect(text('Hiking'), findsOneWidget);
      expect(text('18–35'), findsOneWidget);
      expect(text('Almaty · Medeu · Kok-Zhailau'), findsOneWidget);
      expect(text('5 of 12 going'), findsOneWidget);
      expect(text('7 seats left'), findsOneWidget);
      expect(text('Aida Nur'), findsOneWidget);
      expect(text('6 events · attendance 80 %'), findsOneWidget);
      expect(text('Commercial'), findsOneWidget);
    });

    testWidgets('an organizer with fewer than 3 recorded events shows a dash', (
      tester,
    ) async {
      answer(
        1,
        Right(
          feedPage([
            feedCard(
              organizer: const FeedOrganizerFixture().withoutRate,
            ),
          ]),
        ),
      );
      await pump(tester);

      expect(text('1 event · attendance —'), findsOneWidget);
      expect(text('Commercial'), findsNothing);
    });

    testWidgets('a full event shows Waitlist', (tester) async {
      answer(1, Right(feedPage([feedCard(isFull: true, joined: 11)])));
      await pump(tester);

      expect(text('Waitlist'), findsOneWidget);
      expect(find.textContaining('seats left'), findsNothing);
    });

    testWidgets('shows what a signed-in viewer is on a card', (tester) async {
      answer(
        1,
        Right(
          feedPage([
            feedCard(viewerStatus: FeedViewerStatus.going),
            feedCard(id: 'e-2', viewerStatus: FeedViewerStatus.pending),
            feedCard(
              id: 'e-3',
              viewerStatus: FeedViewerStatus.waitlisted,
              waitlistPosition: 2,
            ),
            feedCard(id: 'e-4', isCancelled: true),
          ]),
        ),
      );
      await pump(tester);

      expect(text("You're going"), findsOneWidget);
      expect(text('Requested'), findsOneWidget);
      expect(text('Waitlist: #2'), findsOneWidget);
      expect(text('Cancelled'), findsOneWidget);
    });

    testWidgets('tapping a card opens its event, the organizer its profile', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard(id: 'e-7')])));
      await pump(tester);

      await tester.tap(text('Sunday hike e-7'));
      await tester.tap(text('Aida Nur'));

      expect(events, ['e-7']);
      expect(organizers, ['u-9']);
    });

    testWidgets('coming back from an event asks for the cards again (NP-2)', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard(id: 'e-7')])));
      await pump(tester);
      verify(() => useCase(const LoadFeedParams())).called(1);

      await tester.tap(text('Sunday hike e-7'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      verify(() => useCase(const LoadFeedParams())).called(1);
    });

    testWidgets('shows no gender, age or reliability value', (tester) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);

      for (final value in shownTexts(tester)) {
        expect(value, isNot(contains(RegExp('reliab|gender|надёжн'))));
      }
    });
  });

  group('search', () {
    testWidgets('the search bar opens the search screen', (tester) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);

      expect(find.text('Find an event, place or activity'), findsOneWidget);
      await tester.tap(find.byType(FeedSearchEntry));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(FeedSearchScreen), findsOneWidget);
    });
  });

  group('paging', () {
    testWidgets('the end of the feed says "That\'s all for now"', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);

      expect(text("That's all for now"), findsOneWidget);
    });

    testWidgets('reaching the end loads the next page', (tester) async {
      answer(1, Right(feedPage([feedCard()], hasNext: true)));
      answer(2, Right(feedPage([feedCard(id: 'e-2')], page: 2)));
      await pump(tester);
      await tester.pump();
      await tester.pump();

      verify(() => useCase(const LoadFeedParams(page: 2))).called(1);
      expect(find.byType(KezinEventCard), findsNWidgets(2));
      expect(text("That's all for now"), findsOneWidget);
    });

    testWidgets('a failed next page shows Retry and keeps the cards', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()], hasNext: true)));
      answer(2, const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);
      await tester.pump();
      await tester.pump();

      expect(text("Couldn't load more events"), findsOneWidget);
      expect(find.byType(KezinEventCard), findsOneWidget);
      answer(2, Right(feedPage([feedCard(id: 'e-2')], page: 2)));
      await tester.tap(text('Try again'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(KezinEventCard), findsNWidgets(2));
    });

    testWidgets('pull to refresh reloads page 1', (tester) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);
      answer(1, Right(feedPage([feedCard(id: 'e-9')])));

      // The pull gesture itself belongs to the platform's RefreshIndicator;
      // here the feed's refresh callback is run, as the gesture would.
      final refreshed = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pump();
      await tester.pump();
      await refreshed;
      await tester.pump();

      verify(() => useCase(const LoadFeedParams())).called(2);
      expect(text('Sunday hike e-9'), findsOneWidget);
    });

    testWidgets(
      'a pull keeps the top in place and spins between the chips and the list',
      (tester) async {
        answer(1, Right(feedPage([feedCard()])));
        await pump(tester);
        final reload = Completer<Either<Failure, FeedPage>>();
        when(
          () => useCase(const LoadFeedParams()),
        ).thenAnswer((_) => reload.future);
        final chips = find.byType(FeedCategoryChips);
        final card = find.byType(KezinEventCard);
        final spinner = find.byType(RefreshProgressIndicator);
        final chipsAtRest = tester.getRect(chips);
        final cardAtRest = tester.getTopLeft(card).dy;

        // The pull has to pass a quarter of the 4000 high test view.
        final gesture = await tester.startGesture(tester.getCenter(card));
        for (var i = 0; i < 30; i++) {
          await gesture.moveBy(const Offset(0, 100));
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(tester.getRect(chips), chipsAtRest);
        expect(
          tester.getTopLeft(spinner).dy,
          greaterThanOrEqualTo(chipsAtRest.bottom),
        );
        expect(tester.getTopLeft(card).dy, greaterThan(cardAtRest));

        await gesture.up();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(tester.getRect(chips), chipsAtRest);
        expect(
          tester.getTopLeft(spinner).dy,
          greaterThanOrEqualTo(chipsAtRest.bottom),
        );
        expect(
          tester.getBottomLeft(spinner).dy,
          lessThanOrEqualTo(
            tester.getBottomLeft(find.byType(FeedRefreshGap)).dy,
          ),
        );

        reload.complete(Right(feedPage([feedCard()])));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        expect(spinner, findsNothing);
        expect(tester.getTopLeft(card).dy, cardAtRest);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });

  group('few events and an empty city (Story 103.7)', () {
    const places = [
      PopularPlace(
        id: 'p-1',
        name: 'Central Park',
        kindLabel: 'Nature · park',
      ),
      PopularPlace(id: 'p-2', name: 'Chess Cafe'),
    ];

    testWidgets('two events show the block with both actions', (tester) async {
      storedFilters = const FeedFilters(hasFreeSeats: true);
      answer(1, Right(feedPage([feedCard(), feedCard(id: 'e-2')])));
      await pump(tester, canCreate: true);

      expect(find.byType(KezinEventCard), findsNWidgets(2));
      expect(text('Not many events yet'), findsOneWidget);
      expect(text('Widen filters'), findsOneWidget);
      expect(text("That's all for now"), findsNothing);

      await tester.tap(text('Create an event'));
      expect(created, [null]);
    });

    testWidgets('Widen filters opens the filter sheet', (tester) async {
      storedFilters = const FeedFilters(hasFreeSeats: true);
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester, canCreate: true);

      await tester.tap(text('Widen filters'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      // The options could not load in this harness: the sheet is shown.
      expect(find.byType(KezinBottomSheet<FeedFilters>), findsOneWidget);
    });

    testWidgets('without filters only Create an event is offered', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester, canCreate: true);

      expect(text('Not many events yet'), findsOneWidget);
      expect(text('Widen filters'), findsNothing);
    });

    testWidgets('no route and no filter: the plain end of the feed', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()])));
      await pump(tester);

      expect(text('Not many events yet'), findsNothing);
      expect(text("That's all for now"), findsOneWidget);
      expect(text('Create an event'), findsNothing);
    });

    testWidgets('three events and the end offer Create an event only', (
      tester,
    ) async {
      answer(
        1,
        Right(feedPage([feedCard(), feedCard(id: 'e-2'), feedCard(id: 'e-3')])),
      );
      await pump(tester, canCreate: true);

      expect(text('Not many events yet'), findsNothing);
      expect(text("That's all for now"), findsOneWidget);
      expect(text('Create an event'), findsOneWidget);
    });

    testWidgets('an empty city shows the popular places and Be the first', (
      tester,
    ) async {
      answer(1, Right(feedPage(const [])));
      await pump(tester, canCreate: true, places: places);

      expect(text('Popular places'), findsOneWidget);
      expect(text('Central Park'), findsOneWidget);
      expect(text('No events yet'), findsNWidgets(2));
      expect(text('Be the first'), findsOneWidget);
      expect(find.byType(KezinLocationCard), findsNWidgets(2));
      // The Figma tile, with the kind, the name and the count only.
      expect(
        tester.getSize(find.byType(KezinLocationCard).first).width,
        KezinSize.locationCardTileWidth,
      );
      // Search and filters stay above.
      expect(find.byType(FeedSearchEntry), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is KezinIconButton && widget.semanticLabel == 'Filters',
        ),
        findsOneWidget,
      );

      // The card opens the place, which holds "Create an event here" (AC13).
      await tester.tap(text('Central Park'));
      expect(openedPlaces, ['p-1']);
      expect(created, isEmpty);
    });

    testWidgets('Be the first creates an event', (tester) async {
      answer(1, Right(feedPage(const [])));
      await pump(tester, canCreate: true, places: places);

      await tester.tap(text('Create an event'));

      expect(created, [null]);
    });

    testWidgets(
      'without the create route the places show without Be the first',
      (
        tester,
      ) async {
        answer(1, Right(feedPage(const [])));
        await pump(tester, places: places);

        expect(text('Central Park'), findsOneWidget);
        expect(text('Be the first'), findsNothing);
      },
    );

    testWidgets('no places and no route: the plain empty state', (
      tester,
    ) async {
      answer(1, Right(feedPage(const [])));
      await pump(tester);

      expect(text('Popular places'), findsNothing);
      expect(text('Try again'), findsOneWidget);
    });

    testWidgets('filters with no match offer Reset filters, not places', (
      tester,
    ) async {
      storedFilters = const FeedFilters(hasFreeSeats: true);
      answer(1, Right(feedPage(const [])));
      await pump(tester, canCreate: true, places: places);

      expect(text('Reset filters'), findsOneWidget);
      expect(text('Popular places'), findsNothing);
    });

    testWidgets('ru and kk are complete', (tester) async {
      answer(1, Right(feedPage(const [])));
      await pump(tester, locale: 'ru', canCreate: true, places: places);
      expect(text('Популярные места'), findsOneWidget);
      expect(text('Будьте первым'), findsOneWidget);
      expect(text('Пока нет встреч'), findsNWidgets(2));

      answer(1, Right(feedPage(const [])));
      await pump(tester, locale: 'kk', canCreate: true, places: places);
      expect(text('Танымал орындар'), findsOneWidget);
      expect(text('Бірінші болыңыз'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('offline with a cache shows the banner over the cards', (
      tester,
    ) async {
      answer(1, Right(feedPage([feedCard()], fromCache: true)));
      await pump(tester);

      expect(
        text('No connection. Showing the events loaded last.'),
        findsOneWidget,
      );
      expect(find.byType(KezinEventCard), findsOneWidget);
    });

    testWidgets('offline without a cache shows the error with Retry', (
      tester,
    ) async {
      answer(1, const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      expect(text('No connection'), findsOneWidget);
      answer(1, Right(feedPage([feedCard()])));
      await tester.tap(text('Try again'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(KezinEventCard), findsOneWidget);
    });

    testWidgets('Retry keeps the error on screen with its button loading', (
      tester,
    ) async {
      answer(1, const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      final reload = Completer<Either<Failure, FeedPage>>();
      when(() => useCase(any())).thenAnswer((_) => reload.future);
      await tester.tap(text('Try again'));
      await tester.pump();

      expect(text('No connection'), findsOneWidget);
      expect(text('Loading events'), findsNothing);
      expect(
        tester
            .widget<KezinButton>(find.widgetWithText(KezinButton, 'Try again'))
            .loading,
        isTrue,
      );

      reload.complete(Right(feedPage([feedCard()])));
      await tester.pump();
      await tester.pump();
      expect(find.byType(KezinEventCard), findsOneWidget);
    });

    testWidgets('a guest over the rate limit sees the one-minute message', (
      tester,
    ) async {
      answer(1, const Left(FeedRateLimitedFailure(source: 'test')));
      await pump(tester);

      expect(text('Too many requests'), findsOneWidget);
      expect(text('Try again in a minute.'), findsOneWidget);
    });

    testWidgets('another failure shows the error with Retry', (tester) async {
      answer(1, const Left(UnknownFailure(source: 'test')));
      await pump(tester);

      expect(text("Couldn't load the feed"), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
    });

    testWidgets('an empty feed shows the empty state', (tester) async {
      answer(1, Right(feedPage([])));
      await pump(tester);

      expect(text('No events yet'), findsOneWidget);
    });

    testWidgets('while loading it shows the loading state', (tester) async {
      final completer = Completer<Either<Failure, FeedPage>>();
      when(() => useCase(any())).thenAnswer((_) => completer.future);
      await pump(tester);

      expect(text('Loading events'), findsOneWidget);
      completer.complete(Right(feedPage([feedCard()])));
      await tester.pump();
      await tester.pump();
      expect(text('Loading events'), findsNothing);
    });
  });

  group('localization', () {
    for (final locale in ['en', 'ru', 'kk']) {
      testWidgets('$locale uses no forbidden word', (tester) async {
        answer(
          1,
          Right(
            feedPage([
              feedCard(),
              feedCard(id: 'e-2', isFull: true),
              feedCard(id: 'e-3', group: FeedTimeGroup.later),
            ]),
          ),
        );
        await pump(tester, locale: locale);

        for (final value in shownTexts(tester)) {
          expect(
            value,
            isNot(contains(_forbidden[locale] ?? RegExp('.^'))),
            reason: value,
          );
        }
      });
    }
  });

  group('accessibility (NFR-06)', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      // Without covers: the contrast check runs real async work, where
      // the image cache would reach for a platform plugin.
      answer(
        1,
        Right(
          feedPage([
            feedCard(withCover: false),
            feedCard(id: 'e-2', withCover: false),
          ]),
        ),
      );
      await pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      answer(1, Right(feedPage([feedCard(), feedCard(id: 'e-2')])));
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
