import 'dart:async';

import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_route_links.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_page_rate_limited_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/event_page_fixtures.dart';

class _MockUseCase extends Mock implements GetEventPageUseCase {}

/// Words the product never uses (CLAUDE.md rule 4).
final _forbidden = {
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

void main() {
  usePackageAssets();

  late _MockUseCase useCase;
  late int backs;
  late List<EventMapPoint> routes;

  setUpAll(() => registerFallbackValue(const GetEventPageParams('x')));

  setUp(() {
    useCase = _MockUseCase();
    backs = 0;
    routes = [];
  });

  void answer(Either<Failure, EventPageDetail> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<EventPageBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = EventPageBloc('e-1', useCase)
      ..add(const EventPageEvent.started());
    addTearDown(() => unawaited(bloc.close()));
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: Locale(locale),
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientEventsLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientEventsLocalizations.supportedLocales,
          home: Scaffold(
            body: EventPageView(
              onBack: () => backs++,
              onRoute: routes.add,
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

  group('content', () {
    testWidgets('shows the public details of a published event', (
      tester,
    ) async {
      answer(Right(eventDetail()));
      await pump(tester);

      expect(text('Sunday hike to Kok-Zhailau'), findsOneWidget);
      expect(text('Hiking'), findsOneWidget);
      expect(text('18–35'), findsOneWidget);
      expect(
        text('An easy hike with a picnic on top. Bring water.'),
        findsOneWidget,
      );
      // 2026-12-06 08:00 – 13:00 in Almaty (UTC+5).
      expect(
        find.textContaining('Sun, Dec 6, 2026 · 08:00 – 13:00'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Medeu, Almaty'),
        findsOneWidget,
      );
      // joined_count + 1 of capacity (D-4): 4 joined, the organizer counts.
      expect(
        find.textContaining('5 of 12 going · 7 seats left'),
        findsOneWidget,
      );
      expect(text('Languages: Russian, Kazakh'), findsOneWidget);
      expect(text('Level: beginner'), findsOneWidget);
      expect(text('Bring: Trekking shoes'), findsOneWidget);
    });

    testWidgets('the organizer block has stats and the Commercial badge', (
      tester,
    ) async {
      answer(Right(eventDetail()));
      await pump(tester);

      expect(text('Aida Nur · event author'), findsOneWidget);
      expect(
        text('6 events posted · 11 attended · Attendance 80 %'),
        findsOneWidget,
      );
      expect(text('Commercial'), findsOneWidget);
    });

    testWidgets('the organizer shows a dash before 3 recorded events', (
      tester,
    ) async {
      answer(
        Right(
          eventDetail(
            organizer: const EventOrganizerInfoFixture().withoutRate,
          ),
        ),
      );
      await pump(tester);

      expect(find.textContaining('Attendance —'), findsOneWidget);
      expect(text('Commercial'), findsNothing);
    });

    testWidgets('no participant names or avatars; the organizer is one '
        'action (BRQ-02 AC13, BRQ-03 A6)', (tester) async {
      answer(Right(eventDetail()));
      await pump(tester);

      expect(find.byType(KezinParticipantRow), findsNothing);
      expect(find.byType(KezinAvatarStack), findsNothing);
      // One avatar only: the organizer's, inside the one organizer action.
      expect(find.byType(KezinAvatar), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(KezinAvatar),
          matching: find.byType(KezinPressable),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: text('Aida Nur · event author'),
          matching: find.byType(KezinPressable),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a deleted organizer is not an action', (tester) async {
      answer(
        Right(
          eventDetail(organizer: const EventOrganizerInfoFixture().deleted),
        ),
      );
      await pump(tester);

      expect(
        find.ancestor(
          of: find.byType(KezinAvatar),
          matching: find.byType(KezinPressable),
        ),
        findsNothing,
      );
    });

    testWidgets('has no Join, Share or author actions yet', (tester) async {
      answer(Right(eventDetail()));
      await pump(tester);

      expect(find.byType(KezinButton), findsOneWidget); // only "Route"
      expect(text('Route'), findsOneWidget);
    });

    testWidgets('a full open event says Full and Waitlist', (tester) async {
      answer(Right(eventDetail(joinedCount: 11, isFull: true)));
      await pump(tester);

      expect(
        find.textContaining('12 of 12 going · Full · Waitlist'),
        findsOneWidget,
      );
    });

    testWidgets('a full approval event shows Full without a waitlist', (
      tester,
    ) async {
      answer(
        Right(eventDetail(joinedCount: 11, isFull: true, waitlistOpen: false)),
      );
      await pump(tester);

      expect(find.textContaining('12 of 12 going · Full'), findsOneWidget);
      expect(find.textContaining('Waitlist'), findsNothing);
    });

    testWidgets('a completed event is marked ended and has no seats', (
      tester,
    ) async {
      answer(Right(eventDetail(state: EventLifecycle.completed)));
      await pump(tester);

      expect(text('Event ended'), findsOneWidget);
      expect(find.textContaining('going'), findsNothing);
    });

    testWidgets('an event under review is marked and has no seats (AC9)', (
      tester,
    ) async {
      answer(Right(eventDetail(state: EventLifecycle.underReview)));
      await pump(tester);

      expect(text('Under review'), findsOneWidget);
      expect(find.textContaining('going'), findsNothing);
    });

    testWidgets('a declined event is back in Draft with the reason (S4.2)', (
      tester,
    ) async {
      answer(
        Right(
          eventDetail(
            state: EventLifecycle.draft,
            returnReason: 'The description is too short',
          ),
        ),
      );
      await pump(tester);

      expect(text('Returned to draft'), findsOneWidget);
      expect(text('Reason: The description is too short'), findsOneWidget);
    });

    testWidgets('a cancelled event shows its reason', (tester) async {
      answer(
        Right(
          eventDetail(
            state: EventLifecycle.cancelled,
            cancelReasonLabel: 'Bad weather',
          ),
        ),
      );
      await pump(tester);

      expect(text('Event cancelled'), findsOneWidget);
      expect(text('Reason: Bad weather'), findsOneWidget);
    });

    testWidgets('the typed text of an "Other" reason replaces its category '
        '(BRQ-04 S3)', (tester) async {
      answer(
        Right(
          eventDetail(
            state: EventLifecycle.cancelled,
            cancelReasonLabel: 'Other reason',
            cancelReasonText: 'The hall is closed',
          ),
        ),
      );
      await pump(tester);

      expect(text('Reason: The hall is closed'), findsOneWidget);
      expect(text('Reason: Other reason'), findsNothing);
    });
  });

  group('where', () {
    testWidgets('both places with their labels and the route button, no map '
        '(BRQ-14 AC7)', (tester) async {
      answer(Right(eventDetail()));
      await pump(tester);

      expect(
        text('Meeting point: Medeu parking (at the main gate)'),
        findsOneWidget,
      );
      expect(text('Event: Kok-Zhailau, Almaty'), findsOneWidget);
      expect(text('Route'), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsNothing);
    });

    testWidgets('an event without a Meeting Point shows its location only', (
      tester,
    ) async {
      answer(Right(eventDetail(meetingPoint: null)));
      await pump(tester);

      expect(text('Event: Kok-Zhailau, Almaty'), findsOneWidget);
      expect(find.textContaining('Meeting point'), findsNothing);
    });

    testWidgets('Route opens the Meeting Point', (tester) async {
      answer(Right(eventDetail()));
      await pump(tester);

      await tester.tap(text('Route'));

      expect(routes.single.address, 'Medeu parking');
    });

    testWidgets('Route opens the Event Location without a Meeting Point', (
      tester,
    ) async {
      answer(Right(eventDetail(meetingPoint: null)));
      await pump(tester);

      await tester.tap(text('Route'));

      expect(routes.single.address, 'Kok-Zhailau, Almaty');
    });

    testWidgets('a catalog place shows the hours of the event date', (
      tester,
    ) async {
      answer(Right(eventDetail(place: catalogPlace)));
      await pump(tester);

      expect(text('Medeu rink'), findsOneWidget);
      expect(text('Venue · sports'), findsOneWidget);
      // 24:00 reads as 00:00.
      expect(text('Open 10:00–00:00'), findsOneWidget);
      // The shared place card; the page has no count of upcoming events.
      final card = tester.widget<KezinLocationCard>(
        find.byType(KezinLocationCard),
      );
      expect(card.activityLabel, isNull);
    });

    testWidgets('a closed place says so, with the date of the check', (
      tester,
    ) async {
      answer(
        Right(
          eventDetail(
            place: catalogPlace.copyWithHours(
              closed: true,
              checkedAt: DateTime(2026, 11, 12),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('Closed on this date · as of Nov 12'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('EVENT_NOT_FOUND shows "Event not found" and Back', (
      tester,
    ) async {
      answer(const Left(EventNotFoundFailure(source: 'test')));
      await pump(tester);

      expect(text('Event not found'), findsOneWidget);
      expect(text('Try again'), findsNothing);
      await tester.tap(text('Back'));
      expect(backs, 1);
    });

    testWidgets('offline shows the no connection state with Retry', (
      tester,
    ) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      final bloc = await pump(tester);

      expect(text('No connection'), findsOneWidget);
      answer(Right(eventDetail()));
      await tester.tap(text('Try again'));
      await tester.pump();
      await tester.pump();

      expect(bloc.state.event, isNotNull);
      expect(text('Sunday hike to Kok-Zhailau'), findsOneWidget);
    });

    testWidgets(
      'Retry keeps the error on screen with its button loading',
      (tester) async {
        answer(const Left(NoConnectionFailure(source: 'test')));
        await pump(tester);

        final reload = Completer<Either<Failure, EventPageDetail>>();
        when(() => useCase(any())).thenAnswer((_) => reload.future);
        await tester.tap(text('Try again'));
        await tester.pump();

        expect(text('No connection'), findsOneWidget);
        expect(text('Loading the event'), findsNothing);
        expect(
          find.byWidgetPredicate((w) => w is KezinButton && w.loading),
          findsOneWidget,
        );

        reload.complete(Right(eventDetail()));
        await tester.pump();
        await tester.pump();
        expect(text('Sunday hike to Kok-Zhailau'), findsOneWidget);
      },
    );

    testWidgets('a rate limit says to try again in a minute', (tester) async {
      answer(const Left(EventPageRateLimitedFailure(source: 'test')));
      await pump(tester);

      expect(text('Too many requests'), findsOneWidget);
      expect(text('Try again in a minute.'), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
    });

    testWidgets('another failure shows the error with Retry', (tester) async {
      answer(const Left(UnknownFailure(source: 'test')));
      await pump(tester);

      expect(text("Couldn't load the event"), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
    });

    testWidgets('while loading it shows the loading state', (tester) async {
      final completer = Completer<Either<Failure, EventPageDetail>>();
      when(() => useCase(any())).thenAnswer((_) => completer.future);
      await pump(tester);

      expect(text('Loading the event'), findsOneWidget);
      completer.complete(Right(eventDetail()));
      await tester.pump();
      await tester.pump();
      expect(text('Loading the event'), findsNothing);
    });
  });

  group('localization', () {
    for (final locale in ['en', 'ru', 'kk']) {
      testWidgets('$locale uses no forbidden word', (tester) async {
        answer(Right(eventDetail(place: catalogPlace)));
        await pump(tester, locale: locale);

        for (final value in shownTexts(tester)) {
          expect(value, isNot(contains(_forbidden[locale])), reason: value);
        }
        expect(
          find.textContaining('going'),
          locale == 'en' ? findsOneWidget : findsNothing,
        );
      });
    }
  });

  group('route links', () {
    const point = EventMapPoint(
      address: 'x',
      latitude: 43.15,
      longitude: 77.06,
    );

    const twoGis = 'dgis://2gis.ru/routeSearch/rsType/car/to/77.06,43.15';

    test('2GIS comes first, with only the destination, longitude first', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        expect(routeUris(point, platform: platform).first.toString(), twoGis);
      }
    });

    test('Android and others fall back to a geo URI', () {
      expect(
        routeUris(point, platform: TargetPlatform.android).last.toString(),
        'geo:43.15,77.06?q=43.15,77.06',
      );
    });

    test('iOS falls back to Apple Maps', () {
      expect(
        routeUris(point, platform: TargetPlatform.iOS).last.toString(),
        'https://maps.apple.com/?daddr=43.15%2C77.06',
      );
    });

    test('with 2GIS installed nothing else opens', () async {
      final opened = <Uri>[];
      await openRoute(
        point,
        launch: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      expect(opened.map((uri) => uri.scheme), ['dgis']);
    });

    test('without 2GIS the map app opens', () async {
      final opened = <Uri>[];
      await openRoute(
        point,
        launch: (uri) async {
          opened.add(uri);
          return uri.scheme != 'dgis';
        },
      );
      expect(opened, routeUris(point));
    });

    test(
      'an error of the first app still tries the next; no app is quiet',
      () async {
        final opened = <Uri>[];
        await openRoute(
          point,
          launch: (uri) {
            opened.add(uri);
            throw Exception('no app');
          },
        );
        expect(opened, hasLength(2));
      },
    );
  });

  group('accessibility (NFR-06)', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      answer(Right(eventDetail()));
      await pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      answer(Right(eventDetail()));
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
