import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/usecases/count_feed_matches_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filter_options_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/domain/usecases/save_feed_filters_use_case.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remember_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remove_recent_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/search_events_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/set_feed_event_saved_use_case.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/feed_fixtures.dart';

class _MockSetSaved extends Mock implements SetFeedEventSavedUseCase {}

class _MockSearch extends Mock implements SearchEventsUseCase {}

class _MockLoadRecents extends Mock implements LoadRecentSearchesUseCase {}

class _MockRemoveRecent extends Mock implements RemoveRecentSearchUseCase {}

class _MockClearRecents extends Mock implements ClearRecentSearchesUseCase {}

class _MockRemember extends Mock implements RememberSearchUseCase {}

class _MockLoadFilters extends Mock implements LoadFeedFiltersUseCase {}

class _MockSaveFilters extends Mock implements SaveFeedFiltersUseCase {}

class _MockOptions extends Mock implements LoadFeedFilterOptionsUseCase {}

class _MockCount extends Mock implements CountFeedMatchesUseCase {}

const _options = FeedFilterOptions(
  cities: [
    CatalogCity(id: 'almaty', slug: 'almaty', name: 'Almaty', isDefault: true),
  ],
  categories: [
    CatalogCategory(id: 'run', slug: 'running', name: 'Running', position: 1),
    CatalogCategory(id: 'chess', slug: 'chess', name: 'Chess', position: 2),
  ],
  baseCityId: 'almaty',
);

void main() {
  usePackageAssets();

  late _MockSearch search;
  late _MockLoadRecents loadRecents;
  late _MockRemoveRecent removeRecent;
  late _MockClearRecents clearRecents;
  late _MockRemember remember;

  setUpAll(() {
    registerFallbackValue(const SearchEventsParams(text: ''));
    registerFallbackValue(const NoParams());
    registerFallbackValue(FeedFilters.empty);
  });

  setUp(() {
    search = _MockSearch();
    loadRecents = _MockLoadRecents();
    removeRecent = _MockRemoveRecent();
    clearRecents = _MockClearRecents();
    remember = _MockRemember();
    when(
      () => loadRecents(any()),
    ).thenAnswer((_) async => const Right(<String>[]));
    when(() => remember(any())).thenAnswer((_) async => const Right(unit));
    when(() => search(any())).thenAnswer(
      (_) async => Right(feedPage([feedCard()], hasNext: true)),
    );
  });

  SearchBloc build() {
    final bloc = SearchBloc(
      search,
      loadRecents,
      removeRecent,
      clearRecents,
      remember,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> pause() => Future<void>.delayed(
    SearchBloc.defaultPause + const Duration(milliseconds: 60),
  );

  group('SearchBloc', () {
    test('start shows the recent queries', () async {
      when(
        () => loadRecents(any()),
      ).thenAnswer((_) async => const Right(['chess', 'run']));
      final bloc = build()..add(const SearchEvent.started());

      await bloc.stream.firstWhere((s) => s.recents.length == 2);

      expect(bloc.state.isSearching, isFalse);
    });

    test('a query is searched after 300 ms; typing on replaces it', () async {
      final bloc = build()
        ..add(const SearchEvent.queryChanged(text: 'ch'))
        ..add(const SearchEvent.queryChanged(text: 'che'));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      expect(bloc.state.events, [feedCard()]);
      expect(bloc.state.hasNext, isTrue);
      verify(
        () => search(const SearchEventsParams(text: 'che')),
      ).called(1);
      verifyNever(() => search(const SearchEventsParams(text: 'ch')));
    });

    test('nothing is asked before the pause ends', () async {
      final bloc = build()..add(const SearchEvent.queryChanged(text: 'chess'));
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(bloc.state.status.isLoading, isTrue);
      verifyNever(() => search(any()));
      await pause();
      verify(() => search(any())).called(1);
    });

    test('a submitted query is searched at once and remembered', () async {
      final bloc = build()
        ..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      verify(
        () => search(const SearchEventsParams(text: 'chess', remember: true)),
      ).called(1);
    });

    test(
      'a short query shows the recent queries and searches nothing',
      () async {
        when(
          () => loadRecents(any()),
        ).thenAnswer((_) async => const Right(['chess']));
        final bloc = build()
          ..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
        await bloc.stream.firstWhere((s) => s.status.isSuccess);

        bloc.add(const SearchEvent.queryChanged(text: 'c'));
        await bloc.stream.firstWhere((s) => s.recents.isNotEmpty);

        expect(bloc.state.events, isEmpty);
        expect(bloc.state.status.isSuccess, isFalse);
        expect(bloc.state.isSearching, isFalse);
      },
    );

    test('a failure is an error state', () async {
      when(() => search(any())).thenAnswer(
        (_) async => const Left(FeedRateLimitedFailure(source: 'test')),
      );
      final bloc = build()
        ..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
      await bloc.stream.firstWhere((s) => s.status.isError);
    });

    test('the next page appends and skips a card it already has', () async {
      when(() => search(const SearchEventsParams(text: 'chess', page: 2)))
          .thenAnswer(
            (_) async => Right(
              feedPage([feedCard(), feedCard(id: 'e-2')], page: 2),
            ),
          );
      final bloc = build()
        ..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      bloc.add(const SearchEvent.nextPageRequested());
      await bloc.stream.firstWhere((s) => s.page == 2 && !s.isLoadingMore);

      expect(bloc.state.events.map((e) => e.eventId), ['e-1', 'e-2']);
      expect(bloc.state.hasNext, isFalse);
    });

    test('a failed next page keeps the cards and offers Retry', () async {
      when(() => search(const SearchEventsParams(text: 'chess', page: 2)))
          .thenAnswer(
            (_) async => const Left(NoConnectionFailure(source: 'test')),
          );
      final bloc = build()
        ..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      bloc.add(const SearchEvent.nextPageRequested());
      await bloc.stream.firstWhere((s) => s.loadMoreFailure != null);

      expect(bloc.state.events, hasLength(1));
      expect(bloc.state.isLoadingMore, isFalse);
    });

    test('removing and clearing change the recent queries', () async {
      when(
        () => removeRecent(any()),
      ).thenAnswer((_) async => const Right(['run']));
      when(
        () => clearRecents(any()),
      ).thenAnswer((_) async => const Right(<String>[]));
      final bloc = build()..add(const SearchEvent.recentRemoved('chess'));
      await bloc.stream.firstWhere((s) => s.recents.length == 1);
      verify(() => removeRecent('chess')).called(1);

      bloc.add(const SearchEvent.recentsCleared());
      await bloc.stream.firstWhere((s) => s.recents.isEmpty);
    });

    test('opening a result keeps the query', () async {
      final bloc = build()..add(const SearchEvent.resultOpened('chess'));
      await Future<void>.delayed(Duration.zero);

      verify(() => remember('chess')).called(1);
      expect(bloc.state.query, isEmpty);
    });
  });

  group('FeedSearchScreen', () {
    late FeedFiltersBloc filtersBloc;
    late List<String> opened;
    late _MockSaveFilters saveFilters;

    Future<SearchBloc> pump(
      WidgetTester tester, {
      FeedFilters stored = FeedFilters.empty,
      String locale = 'en',
    }) async {
      tester.view.physicalSize = const Size(600, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      opened = [];
      final loadFilters = _MockLoadFilters();
      when(() => loadFilters(any())).thenAnswer((_) async => Right(stored));
      saveFilters = _MockSaveFilters();
      when(() => saveFilters(any())).thenAnswer(
        (invocation) async =>
            Right(invocation.positionalArguments.single as FeedFilters),
      );
      filtersBloc = FeedFiltersBloc(loadFilters, saveFilters)
        ..add(const FeedFiltersEvent.started());
      addTearDown(() => unawaited(filtersBloc.close()));
      final loadOptions = _MockOptions();
      when(
        () => loadOptions(any()),
      ).thenAnswer((_) async => const Right(_options));
      final optionsBloc = FilterOptionsBloc(loadOptions)
        ..add(const FilterOptionsEvent.started(languageCode: 'en'));
      addTearDown(() => unawaited(optionsBloc.close()));
      final searchBloc = SearchBloc(
        search,
        loadRecents,
        removeRecent,
        clearRecents,
        remember,
      );
      addTearDown(() => unawaited(searchBloc.close()));
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: searchBloc),
            BlocProvider.value(value: filtersBloc),
            BlocProvider.value(value: optionsBloc),
            BlocProvider(create: (_) => FeedSaveBloc(_MockSetSaved())),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            theme: KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientFeedLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientFeedLocalizations.supportedLocales,
            home: FeedSearchScreen(
              onOpenEvent: opened.add,
              onOpenOrganizer: (_) {},
              createFilterPanel: () => FilterPanelBloc(_MockCount()),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return searchBloc;
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump();
    }

    Future<void> afterPause(WidgetTester tester) async {
      await tester.pump(SearchBloc.defaultPause);
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('opens with recent and frequent queries', (
      tester,
    ) async {
      when(
        () => loadRecents(any()),
      ).thenAnswer((_) async => const Right(['chess club', 'volleyball']));

      await pump(tester);

      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('chess club'), findsOneWidget);
      expect(find.text('volleyball'), findsOneWidget);
      expect(find.text('Clear history'), findsOneWidget);
      expect(find.text('Frequent searches'), findsOneWidget);
      expect(find.text('Kok-Zhailau'), findsOneWidget);
    });

    testWidgets('a recent query is searched at once', (tester) async {
      when(
        () => loadRecents(any()),
      ).thenAnswer((_) async => const Right(['chess club']));
      await pump(tester);

      await tester.tap(find.text('chess club'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      verify(
        () => search(
          const SearchEventsParams(text: 'chess club', remember: true),
        ),
      ).called(1);
      expect(find.text('Sunday hike e-1'), findsOneWidget);
    });

    testWidgets('typing 2 characters shows the results after the pause', (
      tester,
    ) async {
      await pump(tester);

      await type(tester, 'su');
      expect(find.text('Sunday hike e-1'), findsNothing);
      await afterPause(tester);

      expect(find.text('Sunday hike e-1'), findsOneWidget);
      verify(() => search(const SearchEventsParams(text: 'su'))).called(1);
    });

    testWidgets('one character searches nothing', (tester) async {
      await pump(tester);

      await type(tester, 's');
      await afterPause(tester);

      verifyNever(() => search(any()));
    });

    testWidgets('coming back from an event searches again (NP-2)', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'sun');
      await afterPause(tester);
      verify(() => search(const SearchEventsParams(text: 'sun'))).called(1);

      await tester.tap(find.text('Sunday hike e-1'));
      await tester.pump();
      await afterPause(tester);

      verify(() => search(const SearchEventsParams(text: 'sun'))).called(1);
    });

    testWidgets('opening a card keeps the query', (tester) async {
      await pump(tester);
      await type(tester, 'sun');
      await afterPause(tester);

      await tester.tap(find.text('Sunday hike e-1'));
      await tester.pump();
      await afterPause(tester);

      expect(opened, ['e-1']);
      verify(() => remember('sun')).called(1);
    });

    testWidgets('no results: Clear search, and Reset filters when active', (
      tester,
    ) async {
      when(
        () => search(any()),
      ).thenAnswer((_) async => Right(feedPage(const [])));
      await pump(tester, stored: const FeedFilters(hasFreeSeats: true));
      await type(tester, 'zzzz');
      await afterPause(tester);

      expect(find.text('Nothing found'), findsOneWidget);
      expect(find.text('Clear search'), findsOneWidget);
      expect(find.text('Reset filters'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(filtersBloc.state.filters, FeedFilters.empty);
      await afterPause(tester);
    });

    testWidgets('no results without filters offers no Reset filters', (
      tester,
    ) async {
      when(
        () => search(any()),
      ).thenAnswer((_) async => Right(feedPage(const [])));
      await pump(tester);
      await type(tester, 'zzzz');
      await afterPause(tester);

      expect(find.text('Reset filters'), findsNothing);
      await tester.tap(find.text('Clear search'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Recent searches'), findsNothing);
      expect(find.text('Frequent searches'), findsOneWidget);
    });

    testWidgets('a rate limit shows its message with Retry', (tester) async {
      when(() => search(any())).thenAnswer(
        (_) async => const Left(FeedRateLimitedFailure(source: 'test')),
      );
      await pump(tester);
      await type(tester, 'chess');
      await afterPause(tester);

      expect(find.text('Too many requests'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('changing the filters searches again', (tester) async {
      await pump(tester);
      await type(tester, 'sun');
      await afterPause(tester);

      filtersBloc.add(
        const FeedFiltersEvent.applied(FeedFilters(hasFreeSeats: true)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await afterPause(tester);

      verify(() => search(const SearchEventsParams(text: 'sun'))).called(2);
    });

    testWidgets('a frequent query is searched at once', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Kok-Zhailau'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      verify(
        () => search(
          const SearchEventsParams(text: 'Kok-Zhailau', remember: true),
        ),
      ).called(1);
      expect(find.text('Sunday hike e-1'), findsOneWidget);
      expect(filtersBloc.state.filters, FeedFilters.empty);
    });

    testWidgets('the filters show with the results only', (tester) async {
      await pump(tester, stored: const FeedFilters(hasFreeSeats: true));
      expect(find.text('Filters (1)'), findsNothing);
      expect(find.text('Has free seats'), findsNothing);

      await type(tester, 'sun');
      await afterPause(tester);
      expect(find.text('Filters (1)'), findsOneWidget);
      expect(find.text('Has free seats'), findsOneWidget);
    });

    testWidgets('ru is complete', (tester) async {
      await pump(tester, locale: 'ru');

      expect(find.text('Найти встречу, место или занятие'), findsWidgets);
    });
  });
}
