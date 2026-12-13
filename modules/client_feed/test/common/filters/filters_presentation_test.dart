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
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_bar.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../design_system/test/support/package_assets.dart';

class _MockLoadFilters extends Mock implements LoadFeedFiltersUseCase {}

class _MockSaveFilters extends Mock implements SaveFeedFiltersUseCase {}

class _MockOptions extends Mock implements LoadFeedFilterOptionsUseCase {}

class _MockCount extends Mock implements CountFeedMatchesUseCase {}

const _options = FeedFilterOptions(
  cities: [
    CatalogCity(id: 'almaty', slug: 'almaty', name: 'Almaty', isDefault: true),
    CatalogCity(id: 'astana', slug: 'astana', name: 'Astana', isDefault: false),
  ],
  categories: [
    CatalogCategory(id: 'run', slug: 'running', name: 'Running', position: 1),
    CatalogCategory(id: 'chess', slug: 'chess', name: 'Chess', position: 2),
  ],
  baseCityId: 'almaty',
);

/// The filter icon button, found by its accessible name.
Finder filtersButton(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinIconButton && widget.semanticLabel == label,
);

void main() {
  usePackageAssets();

  late _MockLoadFilters loadFilters;
  late _MockSaveFilters saveFilters;
  late _MockOptions loadOptions;
  late _MockCount count;

  setUpAll(() {
    registerFallbackValue(FeedFilters.empty);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    loadFilters = _MockLoadFilters();
    saveFilters = _MockSaveFilters();
    loadOptions = _MockOptions();
    count = _MockCount();
    when(
      () => loadFilters(any()),
    ).thenAnswer((_) async => const Right(FeedFilters.empty));
    when(() => saveFilters(any())).thenAnswer(
      (invocation) async =>
          Right(invocation.positionalArguments.single as FeedFilters),
    );
    when(() => loadOptions(any()))
        .thenAnswer((_) async => const Right(_options));
    when(() => count(any())).thenAnswer((_) async => const Right(5));
  });

  group('FeedFiltersBloc', () {
    FeedFiltersBloc build() {
      final bloc = FeedFiltersBloc(loadFilters, saveFilters);
      addTearDown(bloc.close);
      return bloc;
    }

    test('start shows the stored filters', () async {
      when(() => loadFilters(any())).thenAnswer(
        (_) async => const Right(FeedFilters(hasFreeSeats: true)),
      );
      final bloc = build()..add(const FeedFiltersEvent.started());

      await bloc.stream.firstWhere((s) => s.filters.hasFreeSeats);
    });

    test('applying keeps the filters and counts as applied', () async {
      final bloc = build()
        ..add(const FeedFiltersEvent.applied(FeedFilters(hasFreeSeats: true)));
      await bloc.stream.firstWhere((s) => s.appliedSerial == 1);

      expect(bloc.state.filters.hasFreeSeats, isTrue);
      verify(() => saveFilters(const FeedFilters(hasFreeSeats: true)))
          .called(1);
    });

    test('a failed save keeps the previous filters', () async {
      when(() => saveFilters(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = build()
        ..add(const FeedFiltersEvent.applied(FeedFilters(hasFreeSeats: true)));
      await bloc.stream.firstWhere((s) => s.failureSerial == 1);

      expect(bloc.state.filters, FeedFilters.empty);
      expect(bloc.state.appliedSerial, 0);
      expect(bloc.state.failure, isNotNull);
    });
  });

  group('FilterOptionsBloc', () {
    test('loads the options and keeps them when a retry fails', () async {
      final bloc = FilterOptionsBloc(loadOptions);
      addTearDown(bloc.close);

      bloc.add(const FilterOptionsEvent.started(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.options != null);
      verify(() => loadOptions('en')).called(1);

      when(() => loadOptions(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const FilterOptionsEvent.started(languageCode: 'en'));
      await bloc.stream.firstWhere((s) => s.status.isError);
      expect(bloc.state.options, _options);
    });

    test('a new language replaces a load that runs (BRQ-14 AC2)', () async {
      final english = Completer<Either<Failure, FeedFilterOptions>>();
      when(() => loadOptions('en')).thenAnswer((_) => english.future);
      const russian = FeedFilterOptions(
        cities: [],
        categories: [],
        baseCityId: 'ru',
      );
      when(() => loadOptions('ru'))
          .thenAnswer((_) async => const Right(russian));
      final bloc = FilterOptionsBloc(loadOptions);
      addTearDown(bloc.close);
      bloc.add(const FilterOptionsEvent.started(languageCode: 'en'));
      await pumpEventQueue();

      bloc.add(const FilterOptionsEvent.started(languageCode: 'ru'));
      await pumpEventQueue();
      english.complete(const Right(_options));
      await pumpEventQueue();

      expect(bloc.state.options, russian);
    });
  });

  group('FilterPanelBloc', () {
    test('opens with the applied filters and counts them', () async {
      final bloc = FilterPanelBloc(count);
      addTearDown(bloc.close);

      bloc.add(
        const FilterPanelEvent.started(FeedFilters(hasFreeSeats: true)),
      );
      await bloc.stream.firstWhere((s) => s.count == 5);

      expect(bloc.state.draft.hasFreeSeats, isTrue);
      verify(() => count(const FeedFilters(hasFreeSeats: true))).called(1);
    });

    test('quick changes cost one request for the last draft', () async {
      final bloc = FilterPanelBloc(count);
      addTearDown(bloc.close);

      bloc
        ..add(const FilterPanelEvent.changed(FeedFilters(hasFreeSeats: true)))
        ..add(
          const FilterPanelEvent.changed(
            FeedFilters(hasFreeSeats: true, languages: ['ru']),
          ),
        );
      await bloc.stream.firstWhere((s) => s.count == 5);

      verify(
        () => count(
          const FeedFilters(hasFreeSeats: true, languages: ['ru']),
        ),
      ).called(1);
      verifyNever(() => count(const FeedFilters(hasFreeSeats: true)));
    });

    test('a change clears the number until the new one arrives', () async {
      final bloc = FilterPanelBloc(count);
      addTearDown(bloc.close);
      bloc.add(const FilterPanelEvent.started(FeedFilters.empty));
      await bloc.stream.firstWhere((s) => s.count == 5);

      bloc.add(const FilterPanelEvent.changed(FeedFilters(hasFreeSeats: true)));
      await bloc.stream.firstWhere((s) => s.count == null);
    });

    test('a count that fails leaves the button without a number', () async {
      when(() => count(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      final bloc = FilterPanelBloc(count);
      addTearDown(bloc.close);

      bloc.add(const FilterPanelEvent.started(FeedFilters.empty));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.count, isNull);
    });
  });

  group('FeedFilterBar and sheet', () {
    late FeedFiltersBloc filtersBloc;
    late FilterOptionsBloc optionsBloc;

    Future<void> pump(
      WidgetTester tester, {
      FeedFilters stored = FeedFilters.empty,
      String locale = 'en',
    }) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(
        () => loadFilters(any()),
      ).thenAnswer((_) async => Right(stored));
      filtersBloc = FeedFiltersBloc(loadFilters, saveFilters)
        ..add(const FeedFiltersEvent.started());
      addTearDown(() => unawaited(filtersBloc.close()));
      optionsBloc = FilterOptionsBloc(loadOptions)
        ..add(FilterOptionsEvent.started(languageCode: locale));
      addTearDown(() => unawaited(optionsBloc.close()));
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: filtersBloc),
            BlocProvider.value(value: optionsBloc),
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
            home: Scaffold(
              body: FeedFilterBar(
                createPanel: () => FilterPanelBloc(count),
                field: const SizedBox(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('no filter: a plain button and no chips', (tester) async {
      await pump(tester);

      expect(filtersButton('Filters'), findsOneWidget);
      expect(find.byType(KezinInputChip), findsNothing);
    });

    testWidgets('two filters: the count and two removable chips', (
      tester,
    ) async {
      await pump(
        tester,
        stored: const FeedFilters(
          categoryIds: ['run'],
          hasFreeSeats: true,
        ),
      );

      expect(filtersButton('Filters (2)'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Has free seats'), findsOneWidget);
      expect(find.byType(KezinInputChip), findsNWidgets(2));
    });

    testWidgets('removing a chip applies the rest', (tester) async {
      await pump(
        tester,
        stored: const FeedFilters(
          categoryIds: ['run'],
          hasFreeSeats: true,
        ),
      );
      final chip = tester.widget<KezinInputChip>(
        find.byType(KezinInputChip).last,
      );

      chip.onRemoved?.call();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        filtersBloc.state.filters,
        const FeedFilters(categoryIds: ['run']),
      );
      expect(filtersButton('Filters (1)'), findsOneWidget);
      expect(find.byType(KezinInputChip), findsOneWidget);
    });

    testWidgets('the sheet lists the groups, no gender or age filter', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(filtersButton('Filters'));
      await settle(tester);

      for (final title in [
        'City',
        'Interests',
        'Date',
        'Event language',
        'Seats',
      ]) {
        expect(find.text(title), findsWidgets);
      }
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('Weekend'), findsOneWidget);
      expect(find.text('Own dates'), findsOneWidget);
      expect(find.text('Kazakh'), findsOneWidget);
      expect(find.text('Almaty'), findsOneWidget);
      expect(find.text('Has free seats'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'\b(gender|age)\b', caseSensitive: false)),
        findsNothing,
      );
    });

    testWidgets('a saved city and interest the catalogs dropped do not break '
        'the sheet', (tester) async {
      await pump(
        tester,
        stored: const FeedFilters(
          cityId: 'gone-city',
          categoryIds: ['run', 'gone-interest'],
        ),
      );

      await tester.tap(find.byType(KezinIconButton).first);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(KezinEventFilterContent), findsOneWidget);
      final content = tester.widget<KezinEventFilterContent>(
        find.byType(KezinEventFilterContent),
      );
      expect(content.selectedCityId, 'almaty');
      expect(content.selectedInterestIds, {'run'});
    });

    testWidgets('Apply shows the live number and applies the draft', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(filtersButton('Filters'));
      await settle(tester);

      expect(find.text('Show 5 events'), findsOneWidget);
      when(() => count(any())).thenAnswer((_) async => const Right(1));
      await tester.tap(find.text('Has free seats'));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Show 1 event'), findsOneWidget);
      await tester.tap(find.text('Show 1 event'));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(filtersBloc.state.filters.hasFreeSeats, isTrue);
      expect(filtersButton('Filters (1)'), findsOneWidget);
    });

    testWidgets('Reset clears the draft and closing applies nothing', (
      tester,
    ) async {
      await pump(tester, stored: const FeedFilters(hasFreeSeats: true));
      await tester.tap(filtersButton('Filters (1)'));
      await settle(tester);

      await tester.tap(find.text('Reset'));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await settle(tester);

      expect(filtersBloc.state.filters.hasFreeSeats, isTrue);
      verifyNever(() => saveFilters(FeedFilters.empty));
    });

    testWidgets('a city other than the base is a filter', (tester) async {
      await pump(tester);
      await tester.tap(filtersButton('Filters'));
      await settle(tester);

      await tester.tap(find.text('Astana'));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.textContaining('Show'));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(filtersBloc.state.filters.cityId, 'astana');
    });

    testWidgets('ru is complete', (tester) async {
      await pump(
        tester,
        locale: 'ru',
        stored: const FeedFilters(
          categoryIds: ['run'],
          date: FeedDatePreset.weekend,
        ),
      );

      expect(filtersButton('Фильтры (2)'), findsOneWidget);
      expect(find.text('Выходные'), findsOneWidget);
    });
  });
}
