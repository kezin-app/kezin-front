import 'dart:async';

import 'package:client_plans/gen/l10n/client_plans_localizations.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_my_events_use_case.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_saved_events_use_case.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_use_case.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/my_events_section_list.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/saved_events_list.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

class _MockLoadSaved extends Mock implements LoadSavedEventsUseCase {}

class _MockSetSaved extends Mock implements SetEventSavedUseCase {}

class _MockLoadMyEvents extends Mock implements LoadMyEventsUseCase {}

const _offline = NoConnectionFailure(source: 'test');

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: KezinTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientPlansLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientPlansLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

KezinButton _retryButton(WidgetTester tester) =>
    tester.widget<KezinButton>(find.widgetWithText(KezinButton, 'Retry'));

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const LoadMyEventsParams(PlanSection.upcoming, 'owner'),
    );
  });

  group('SavedEventsBloc retry', () {
    test(
      'keeps the failure while the reload runs, clears it on success',
      () async {
        final load = _MockLoadSaved();
        when(() => load(any())).thenAnswer((_) async => const Left(_offline));
        final bloc = SavedEventsBloc(load, _MockSetSaved())
          ..add(const SavedEventsEvent.loaded());
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.failure, _offline);

        final reload = Completer<Either<Failure, List<SavedEvent>>>();
        when(() => load(any())).thenAnswer((_) => reload.future);
        bloc.add(const SavedEventsEvent.loaded());
        await bloc.stream.firstWhere((state) => state.loading);
        expect(bloc.state.failure, _offline);

        reload.complete(const Right([]));
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.failure, isNull);
        await bloc.close();
      },
    );
  });

  testWidgets('Saved: Retry keeps the error and loads on its button', (
    tester,
  ) async {
    final load = _MockLoadSaved();
    when(() => load(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = SavedEventsBloc(load, _MockSetSaved())
      ..add(const SavedEventsEvent.loaded());
    addTearDown(() => unawaited(bloc.close()));
    await _pump(
      tester,
      BlocProvider.value(
        value: bloc,
        child: SavedEventsList(onFindEvent: () {}),
      ),
    );
    expect(_retryButton(tester).loading, isFalse);

    final reload = Completer<Either<Failure, List<SavedEvent>>>();
    when(() => load(any())).thenAnswer((_) => reload.future);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(KezinStateView), findsOneWidget);
    expect(_retryButton(tester).loading, isTrue);

    reload.complete(const Right([]));
    await tester.pump();
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('My events: Retry keeps the error and loads on its button', (
    tester,
  ) async {
    final load = _MockLoadMyEvents();
    when(() => load(any())).thenAnswer((_) async => const Left(_offline));
    final bloc = MyEventsListBloc(PlanSection.upcoming, 'owner', load)
      ..add(const MyEventsListEvent.loaded());
    addTearDown(() => unawaited(bloc.close()));
    await _pump(
      tester,
      BlocProvider.value(
        value: bloc,
        child: MyEventsSectionList(
          emptyTitle: 'Empty',
          emptyDescription: 'Nothing here',
          onFindEvent: () {},
          onCreateEvent: () {},
        ),
      ),
    );
    expect(_retryButton(tester).loading, isFalse);

    final reload = Completer<Either<Failure, MyEventsList>>();
    when(() => load(any())).thenAnswer((_) => reload.future);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(KezinStateView), findsOneWidget);
    expect(_retryButton(tester).loading, isTrue);

    reload.complete(const Right(MyEventsList(items: [])));
    await tester.pump();
    expect(find.text('Empty'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
