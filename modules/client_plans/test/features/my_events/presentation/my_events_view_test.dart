import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';

class _MockMyEventsListBloc extends Mock implements MyEventsListBloc {}

class _MockSavedEventsBloc extends Mock implements SavedEventsBloc {}

class _MockStackRouter extends Mock implements StackRouter {}

final _start = DateTime(2030, 6, 12, 19);

final _upcoming = [
  PlanItem(
    eventId: 'e-1',
    title: 'Board games at the café',
    role: PlanRole.participant,
    status: PlanStatus.going,
    nextAction: PlanNextAction.showQr,
    startAt: _start,
    endAt: _start.add(const Duration(hours: 2)),
    placeName: 'Coffee Corner, Abay 10',
    chat: const PlanChat(readOnly: false, unreadCount: 3),
  ),
  PlanItem(
    eventId: 'e-2',
    title: 'Morning run in the park',
    role: PlanRole.organizer,
    nextAction: PlanNextAction.scanQr,
    startAt: _start.add(const Duration(days: 1)),
    endAt: _start.add(const Duration(days: 1, hours: 1)),
    placeName: 'Central Park',
    chat: const PlanChat(readOnly: false),
  ),
  PlanItem(
    eventId: 'e-3',
    title: 'Language exchange evening',
    role: PlanRole.participant,
    status: PlanStatus.waitlisted,
    waitlistPosition: 2,
    nextAction: PlanNextAction.none,
    startAt: _start.add(const Duration(days: 2)),
  ),
];

final _saved = [
  SavedEvent(
    eventId: 's-1',
    title: 'Photo walk in the old town',
    state: 'published',
    startAt: _start,
    endAt: _start.add(const Duration(hours: 3)),
    location: 'Panfilov Park',
    seatsLeft: 4,
    isFull: false,
  ),
];

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const MyEventsListEvent.loaded());
    registerFallbackValue(const SavedEventsEvent.loaded());
  });

  late MyEventsListState listState;
  late SavedEventsState savedState;
  late _MockStackRouter router;
  late List<_MockMyEventsListBloc> listBlocs;
  late List<_MockSavedEventsBloc> savedBlocs;

  setUp(() {
    router = _MockStackRouter();
    listBlocs = [];
    savedBlocs = [];
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    listState = MyEventsListState(loading: false, items: _upcoming);
    savedState = SavedEventsState(loading: false, items: _saved);
    GetIt.instance.registerFactoryParam<MyEventsListBloc, PlanSection, String>(
      (_, _) {
        final bloc = _MockMyEventsListBloc();
        when(() => bloc.state).thenReturn(listState);
        when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
        when(bloc.close).thenAnswer((_) async {});
        when(() => bloc.add(any())).thenReturn(null);
        listBlocs.add(bloc);
        return bloc;
      },
    );
    GetIt.instance.registerFactory<SavedEventsBloc>(() {
      final bloc = _MockSavedEventsBloc();
      when(() => bloc.state).thenReturn(savedState);
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(bloc.close).thenAnswer((_) async {});
      when(() => bloc.add(any())).thenReturn(null);
      savedBlocs.add(bloc);
      return bloc;
    });
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> pump(WidgetTester tester, {bool dark = false}) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: dark ? KezinTheme.dark() : KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientPlansLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientPlansLocalizations.supportedLocales,
          home: Scaffold(
            body: SafeArea(
              child: MyEventsView(ownerId: 'user-1', onFindEvent: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('navigation by path', () {
    testWidgets('the card opens the event page', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Board games at the café'));

      verify(
        () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
      ).called(1);
    });

    testWidgets('the next action opens the QR code', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Show QR'));

      verify(
        () => router.pushPath<Object?>(ClientAttendancePaths.eventQrOf('e-1')),
      ).called(1);
    });

    testWidgets('the chat entry opens the chat', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Chat · 3'));

      verify(
        () => router.pushPath<Object?>(ClientChatsPaths.chatOf('e-1')),
      ).called(1);
    });

    testWidgets('a saved card opens the event page', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Photo walk in the old town'));

      verify(
        () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('s-1')),
      ).called(1);
    });
  });

  group('opened again (BRQ-10 S1, AC9)', () {
    testWidgets('every list loads again when the page over it is left', (
      tester,
    ) async {
      await pump(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      for (final bloc in listBlocs) {
        verify(() => bloc.add(const MyEventsListEvent.loaded())).called(1);
      }
      verify(
        () => savedBlocs.single.add(const SavedEventsEvent.loaded()),
      ).called(1);

      navigator.push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();

      for (final bloc in listBlocs) {
        verify(() => bloc.add(const MyEventsListEvent.loaded())).called(1);
      }
      verify(
        () => savedBlocs.single.add(const SavedEventsEvent.loaded()),
      ).called(1);
    });
  });

  group('accessibility (NFR-06)', () {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('Upcoming meets the guidelines ($theme)', (tester) async {
        await pump(tester, dark: dark);
        expect(find.text('Board games at the café'), findsOneWidget);

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('Saved meets the guidelines ($theme)', (tester) async {
        await pump(tester, dark: dark);
        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();
        expect(find.text('Photo walk in the old town'), findsOneWidget);

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('the empty state meets the guidelines ($theme)', (
        tester,
      ) async {
        listState = const MyEventsListState(loading: false);
        await pump(tester, dark: dark);

        await expectAccessibilityGuidelines(tester);
      });
    }

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
