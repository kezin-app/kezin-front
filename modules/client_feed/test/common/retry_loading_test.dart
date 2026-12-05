import 'dart:async';

import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:client_feed/src/common/filters/domain/usecases/load_feed_filter_options_use_case.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/domain/usecases/list_near_you_districts_use_case.dart';
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/district_picker_sheet.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/load_recent_searches_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remember_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/remove_recent_search_use_case.dart';
import 'package:client_feed/src/features/feed/domain/usecases/search_events_use_case.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:client_feed/src/features/onboarding/domain/entities/onboarding_data.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/finish_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/load_onboarding_use_case.dart';
import 'package:client_feed/src/features/onboarding/presentation/blocs/onboarding/onboarding_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/package_assets.dart';
import '../features/feed/support/feed_fixtures.dart';

class _MockLoadFeed extends Mock implements LoadFeedUseCase {}

class _MockSearch extends Mock implements SearchEventsUseCase {}

class _MockLoadRecents extends Mock implements LoadRecentSearchesUseCase {}

class _MockLoadOnboarding extends Mock implements LoadOnboardingUseCase {}

class _MockFinish extends Mock implements FinishOnboardingUseCase {}

class _MockLoadOptions extends Mock implements LoadFeedFilterOptionsUseCase {}

class _MockListDistricts extends Mock implements ListNearYouDistrictsUseCase {}

const _offline = NoConnectionFailure(source: 'test');

/// Retries from an error: while the reload runs the error stays with
/// `isRetrying` set; the answer replaces it.
void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const LoadFeedParams());
    registerFallbackValue(const SearchEventsParams(text: 'x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ListNearYouDistrictsParams(cityId: 'c', languageCode: 'en'),
    );
  });

  test('FeedBloc: Retry keeps the error while it reloads', () async {
    final load = _MockLoadFeed();
    when(() => load(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = FeedBloc(load)..add(const FeedEvent.started());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status.isError);

    final reload = Completer<Either<Failure, FeedPage>>();
    when(() => load(any())).thenAnswer((_) => reload.future);
    bloc.add(const FeedEvent.retried());
    await bloc.stream.firstWhere((s) => s.isRetrying);
    expect(bloc.state.status.isError, isTrue);

    reload.complete(Right(feedPage([feedCard()])));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.isRetrying, isFalse);
  });

  test('SearchBloc: Retry of the same query keeps the error', () async {
    final search = _MockSearch();
    final recents = _MockLoadRecents();
    when(() => recents(any())).thenAnswer((_) async => const Right([]));
    when(() => search(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = SearchBloc(
      search,
      recents,
      _MockRemoveRecent(),
      _MockClearRecents(),
      _MockRemember(),
    )..add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status.isError);

    final reload = Completer<Either<Failure, FeedPage>>();
    when(() => search(any())).thenAnswer((_) => reload.future);
    bloc.add(const SearchEvent.queryChanged(text: 'chess', submitted: true));
    await bloc.stream.firstWhere((s) => s.isRetrying);
    expect(bloc.state.status.isError, isTrue);

    reload.complete(Right(feedPage([feedCard()])));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.isRetrying, isFalse);
  });

  test('OnboardingBloc: Retry keeps the error while it reloads', () async {
    final load = _MockLoadOnboarding();
    when(() => load(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = OnboardingBloc(load, _MockFinish())
      ..add(const OnboardingEvent.started(languageCode: 'en'));
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status.isError);

    final reload = Completer<Either<Failure, OnboardingData>>();
    when(() => load(any())).thenAnswer((_) => reload.future);
    bloc.add(const OnboardingEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.isRetrying);
    expect(bloc.state.status.isError, isTrue);

    reload.complete(const Left(_offline));
    await bloc.stream.firstWhere((s) => !s.isRetrying);
    expect(bloc.state.status.isError, isTrue);
  });

  test('FilterOptionsBloc: Retry keeps the error while it reloads', () async {
    final load = _MockLoadOptions();
    when(() => load(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = FilterOptionsBloc(load)
      ..add(const FilterOptionsEvent.started(languageCode: 'en'));
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status.isError);

    final reload = Completer<Either<Failure, FeedFilterOptions>>();
    when(() => load(any())).thenAnswer((_) => reload.future);
    bloc.add(const FilterOptionsEvent.started(languageCode: 'en'));
    await bloc.stream.firstWhere((s) => s.isRetrying);
    expect(bloc.state.status.isError, isTrue);

    reload.complete(const Left(_offline));
    await bloc.stream.firstWhere((s) => !s.isRetrying);
    expect(bloc.state.status.isError, isTrue);
  });

  test('DistrictPickerBloc: Retry keeps the error while it reloads', () async {
    final list = _MockListDistricts();
    when(() => list(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = DistrictPickerBloc(list)
      ..add(const DistrictPickerEvent.started(cityId: 'c', languageCode: 'en'));
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s.status.isError);

    final reload = Completer<Either<Failure, List<NearYouDistrict>>>();
    when(() => list(any())).thenAnswer((_) => reload.future);
    bloc.add(
      const DistrictPickerEvent.started(cityId: 'c', languageCode: 'en'),
    );
    await bloc.stream.firstWhere((s) => s.isRetrying);
    expect(bloc.state.status.isError, isTrue);

    reload.complete(const Right([NearYouDistrict(id: 'd1', name: 'Almaly')]));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.isRetrying, isFalse);
  });

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientFeedLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientFeedLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    );
    await tester.pump();
  }

  KezinButton retryButton(WidgetTester tester) =>
      tester.widget<KezinButton>(find.widgetWithText(KezinButton, 'Try again'));

  testWidgets('FeedLoadState: retrying keeps the error, its button loads', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FeedLoadState(failure: _offline, retrying: true, onRetry: () {}),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(retryButton(tester).loading, isTrue);
  });

  testWidgets('district picker: Retry keeps the error, its button loads', (
    tester,
  ) async {
    final list = _MockListDistricts();
    when(() => list(any())).thenAnswer((_) async => const Left(_offline));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => unawaited(
            DistrictPickerSheet.show(
              context,
              cityId: 'city',
              create: () => DistrictPickerBloc(list),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(retryButton(tester).loading, isFalse);

    final reload = Completer<Either<Failure, List<NearYouDistrict>>>();
    when(() => list(any())).thenAnswer((_) => reload.future);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(find.byType(KezinStateView), findsOneWidget);
    expect(retryButton(tester).loading, isTrue);

    reload.complete(const Right([NearYouDistrict(id: 'd1', name: 'Almaly')]));
    await tester.pump();
    expect(find.text('Almaly'), findsOneWidget);
  });
}

class _MockRemoveRecent extends Mock implements RemoveRecentSearchUseCase {}

class _MockClearRecents extends Mock implements ClearRecentSearchesUseCase {}

class _MockRemember extends Mock implements RememberSearchUseCase {}
