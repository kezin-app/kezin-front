import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_choice_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_form.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/event_editor_fixtures.dart';

/// Words the product never uses (CLAUDE.md rule 4).
final _forbidden = {
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

class _MockGetPlace extends Mock implements GetEventPlaceUseCase {}

void main() {
  usePackageAssets();

  late _MockGetPlace getPlace;
  late int pickedLocation;
  late int pickedMeeting;

  setUpAll(() => registerFallbackValue(const GetEventPlaceParams('x')));

  setUp(() {
    getPlace = _MockGetPlace();
    pickedLocation = 0;
    pickedMeeting = 0;
    when(() => getPlace(any())).thenAnswer(
      (_) async => const Right(
        PlaceDetails(
          summary: PlaceSummary(
            id: 'place-1',
            name: 'Kok-Zhailau',
            isNature: true,
            addressText: 'Almaty',
            availability: 'open',
          ),
        ),
      ),
    );
  });

  Widget app(Widget home, {String locale = 'en'}) => MaterialApp(
    locale: Locale(locale),
    theme: KezinTheme.light(),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      ClientEventsLocalizations.delegate,
      DesignSystemLocalizations.delegate,
      SharedLocalizations.delegate,
    ],
    supportedLocales: ClientEventsLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );

  /// The form, rebuilt from the Draft each time it reports a change, like
  /// the screen does.
  Future<List<EventDraft>> pumpForm(
    WidgetTester tester,
    EventDraft draft, {
    bool showAll = false,
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final changes = <EventDraft>[];
    var current = draft;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => BlocProvider(
            create: (_) => PlaceHoursBloc(getPlace),
            child: EventEditorForm(
              draft: current,
              categories: const [
                CatalogCategory(
                  id: 'category-1',
                  slug: 'hiking',
                  name: 'Hiking',
                  position: 0,
                ),
              ],
              categoriesFailed: false,
              issues: EventEditorIssueTexts.of(
                context,
                current,
                showAll: showAll,
                now: testNow,
              ),
              onChanged: (value) => setState(() {
                current = value;
                changes.add(value);
              }),
              onPickLocation: () => pickedLocation++,
              onPickMeetingPoint: () => pickedMeeting++,
            ),
          ),
        ),
        locale: locale,
      ),
    );
    await tester.pump();
    return changes;
  }

  testWidgets('a valid Draft shows no error', (tester) async {
    await pumpForm(
      tester,
      validDraft().copyWith(startAt: testNow.add(const Duration(days: 3))),
    );

    expect(find.textContaining('Use 5 to 80'), findsNothing);
    expect(find.text('Fill in this field'), findsNothing);
  });

  testWidgets('a short title shows its error at once and keeps the text', (
    tester,
  ) async {
    await pumpForm(tester, validDraft().copyWith(title: 'abc'));

    expect(find.text('Use 5 to 80 characters'), findsOneWidget);
    expect(find.text('abc'), findsOneWidget);
  });

  testWidgets('empty required fields stay quiet until validation is asked', (
    tester,
  ) async {
    await pumpForm(tester, const EventDraft());
    expect(find.text('Fill in this field'), findsNothing);

    await pumpForm(tester, const EventDraft(), showAll: true);
    expect(find.text('Fill in this field'), findsWidgets);
    expect(find.text('Choose Public or Private'), findsOneWidget);
  });

  testWidgets('an end before the start is an error on the end (AC2)', (
    tester,
  ) async {
    final start = testNow.add(const Duration(days: 3));
    await pumpForm(
      tester,
      validDraft().copyWith(startAt: start, endAt: start),
    );

    expect(find.text('The end must be after the start'), findsOneWidget);
  });

  testWidgets('typing reports the whole changed Draft', (tester) async {
    final changes = await pumpForm(tester, const EventDraft());

    await tester.enterText(find.byType(EditableText).first, 'Sunday hike');

    expect(changes.last.title, 'Sunday hike');
  });

  testWidgets('capacity is typed as digits', (tester) async {
    final changes = await pumpForm(tester, const EventDraft());

    await tester.enterText(find.byType(EditableText).at(2), '12');

    expect(changes.last.capacity, 12);
  });

  testWidgets('rule A5 shows its explanation', (tester) async {
    await pumpForm(
      tester,
      validDraft().copyWith(
        capacity: 2,
        joinPolicy: DraftJoinPolicy.approval,
        joinPolicyAdjusted: true,
      ),
    );

    expect(
      find.text(
        'A public event for 2 people needs your approval for each request, '
        'so it was switched to By approval.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the restriction is a checkbox and drops with it', (
    tester,
  ) async {
    final changes = await pumpForm(tester, validDraft());
    expect(find.text('Reason for the restriction'), findsNothing);

    await tester.tap(find.text('Add a restriction'));
    await tester.pump();

    expect(changes.last.restriction, const DraftRestriction());
    expect(find.text('Reason for the restriction'), findsOneWidget);

    await tester.tap(find.text('Add a restriction'));
    await tester.pump();

    expect(changes.last.restriction, isNull);
  });

  testWidgets('a restriction without a reason shows the error (AC4)', (
    tester,
  ) async {
    await pumpForm(
      tester,
      validDraft().copyWith(
        restriction: const DraftRestriction(gender: DraftGender.female),
      ),
    );

    expect(find.text('Choose a reason for the restriction'), findsOneWidget);
  });

  testWidgets('a minimum age below 18 shows its error', (tester) async {
    await pumpForm(
      tester,
      validDraft().copyWith(
        restriction: const DraftRestriction(
          ageMin: 16,
          justification: DraftJustification.ageAppropriate,
        ),
      ),
    );

    expect(find.text('The minimum is 18'), findsOneWidget);
  });

  group('location (Story 105.2)', () {
    testWidgets('an empty location offers the picker', (tester) async {
      await pumpForm(tester, const EventDraft());

      await tester.tap(find.text('Choose a place or enter an address'));

      expect(pickedLocation, 1);
    });

    testWidgets('a chosen place shows its name and address', (tester) async {
      await pumpForm(tester, validDraft());

      expect(find.text('Kok-Zhailau'), findsOneWidget);
      expect(find.text('Kok-Zhailau, Almaty'), findsOneWidget);
      expect(find.text('The map point is not set yet'), findsNothing);
    });

    testWidgets('a typed address says the map point is not set', (
      tester,
    ) async {
      await pumpForm(
        tester,
        validDraft().copyWith(
          location: const DraftLocation(address: 'Abay 10'),
        ),
      );

      expect(find.text('Abay 10'), findsOneWidget);
      expect(find.text('The map point is not set yet'), findsOneWidget);
    });

    testWidgets('a place closed at the event time shows the warning (AC17)', (
      tester,
    ) async {
      when(() => getPlace(any())).thenAnswer(
        (_) async => const Right(
          PlaceDetails(
            summary: PlaceSummary(
              id: 'place-1',
              name: 'Cafe',
              isNature: false,
              addressText: 'Almaty',
              availability: 'closed',
              hours: PlaceDayHours(
                isClosed: false,
                intervals: [PlaceInterval(opens: '10:00', closes: '22:00')],
              ),
            ),
          ),
        ),
      );
      await pumpForm(tester, validDraft());
      await tester.pump();

      expect(find.text('The place is closed at this time'), findsOneWidget);
      expect(find.text('Open 10:00–22:00'), findsOneWidget);
    });

    testWidgets('an open place shows no warning', (tester) async {
      await pumpForm(tester, validDraft());
      await tester.pump();

      expect(find.text('The place is closed at this time'), findsNothing);
    });

    testWidgets('the meeting point is optional and separate', (tester) async {
      final changes = await pumpForm(
        tester,
        validDraft().copyWith(
          meetingPoint: const DraftMeetingPoint(address: 'Main gate'),
        ),
      );

      expect(find.text('Main gate'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pump();

      expect(changes.last.meetingPoint, isNull);
      expect(find.text('Add a meeting point'), findsOneWidget);
      await tester.tap(find.text('Add a meeting point'));
      expect(pickedMeeting, 1);
    });
  });

  testWidgets('the choice offers Continue draft and New event (AC22)', (
    tester,
  ) async {
    var continued = 0;
    var restarted = 0;
    await tester.pumpWidget(
      app(
        EventEditorChoiceView(
          onContinue: () => continued++,
          onNewEvent: () => restarted++,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Continue draft'));
    await tester.tap(find.text('New event'));

    expect(continued, 1);
    expect(restarted, 1);
  });

  for (final locale in ['en', 'ru', 'kk']) {
    testWidgets('no forbidden word in the $locale texts', (tester) async {
      await pumpForm(
        tester,
        validDraft().copyWith(
          restriction: const DraftRestriction(gender: DraftGender.female),
        ),
        locale: locale,
        showAll: true,
      );

      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data ?? '')
          .join(' ');
      expect(shown, isNot(matches(_forbidden[locale] ?? RegExp(''))));
    });
  }
}
