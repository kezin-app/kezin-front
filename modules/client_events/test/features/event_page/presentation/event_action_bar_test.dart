import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_action_bar.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/participation_effects.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/event_page_fixtures.dart';
import '../support/participation_harness.dart';

/// Words the product never uses (CLAUDE.md rule 4).
final _forbidden = {
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

void main() {
  usePackageAssets();

  late ParticipationHarness harness;
  late int guestTaps;
  late List<String> appeals;

  setUpAll(ParticipationHarness.registerFallbacks);

  setUp(() {
    harness = ParticipationHarness();
    guestTaps = 0;
    appeals = [];
    when(
      () => harness.gate.ensure(any()),
    ).thenAnswer((_) async => const Right(true));
    when(
      () => harness.getEventPage(any()),
    ).thenAnswer((_) async => Right(eventDetail()));
  });

  tearDown(() => harness.dispose());

  /// 2026-12-04 08:00 Almaty: two days before the fixture event.
  DateTime clock() => fixtureStart.subtract(const Duration(days: 2));

  Future<void> pumpBar(
    WidgetTester tester,
    EventPageDetail event, {
    String locale = 'en',
  }) async {
    await tester.pumpWidget(
      harness.app(
        locale: locale,
        home: ParticipationEffects(
          child: EventActionBar(
            event: event,
            clock: clock,
            onGuestAction: () => guestTaps++,
            onAppeal: appeals.add,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('a guest', () {
    testWidgets('taps Join and meets the auth wall, nothing is sent', (
      tester,
    ) async {
      await pumpBar(tester, eventDetail());

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));

      expect(guestTaps, 1);
      verifyNever(() => harness.join(any()));
    });

    testWidgets('sees Join waitlist for a full open event', (tester) async {
      await pumpBar(tester, eventDetail(isFull: true));

      expect(find.text('No seats left. You can join the waitlist.'), findsOne);
      await tester.tap(find.widgetWithText(KezinButton, 'Join waitlist'));
      expect(guestTaps, 1);
    });
  });

  group('a signed-in viewer', () {
    final joinable = eventDetail(viewer: viewerState());

    testWidgets('Join sends the join once with the analytics parameters', (
      tester,
    ) async {
      final completer = Completer<Either<Failure, JoinOutcome>>();
      when(() => harness.join(any())).thenAnswer((_) => completer.future);
      await pumpBar(tester, joinable);

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));
      await tester.pump();
      // A second tap while it runs is ignored: the button shows loading.
      await tester.tap(
        find.widgetWithText(KezinButton, 'Join'),
        warnIfMissed: false,
      );
      await tester.pump();

      final button = tester.widget<KezinButton>(find.byType(KezinButton));
      expect(button.loading, isTrue);
      final params =
          verify(() => harness.join(captureAny())).captured.single
              as JoinEventParams;
      expect(params.categoryId, 'c-1');
      expect(params.eventType, 'public');
      expect(params.gate, harness.gate);

      completer.complete(
        Right(
          JoinSucceeded(
            myParticipation(relation: ParticipationRelation.going),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('You are going'), findsOne);
      expect(find.widgetWithText(KezinButton, 'Join'), findsNothing);
    });

    testWidgets('a joined page reloads its counts', (tester) async {
      when(() => harness.join(any())).thenAnswer(
        (_) async => Right(
          JoinSucceeded(myParticipation(relation: ParticipationRelation.going)),
        ),
      );
      when(() => harness.getEventPage(any())).thenAnswer(
        (_) async => Right(eventDetail(joinedCount: 5)),
      );
      await pumpBar(tester, joinable);

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));
      await tester.pump();
      await tester.pump();

      verify(() => harness.getEventPage(any())).called(1);
    });

    testWidgets('an approval request shows "Request sent"', (tester) async {
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            participationStatus: 'pending',
          ),
        ),
      );

      expect(find.text('Request sent'), findsOne);
    });

    testWidgets('a pending request can be cancelled (BRQ-05 S2, AC15)', (
      tester,
    ) async {
      when(() => harness.cancelRequest(any())).thenAnswer(
        (_) async => Right(myParticipation()),
      );
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            participationStatus: 'pending',
          ),
        ),
      );

      await tester.tap(find.widgetWithText(KezinButton, 'Cancel request'));
      await tester.pump();
      await tester.pump();

      verify(() => harness.cancelRequest(const EventIdParams('e-1'))).called(1);
      verify(() => harness.getEventPage(any())).called(1);
    });

    testWidgets('a restricted viewer\'s pending request shows the appeal', (
      tester,
    ) async {
      when(() => harness.getMine(any())).thenAnswer(
        (_) async => Right(
          myParticipation(
            relation: ParticipationRelation.pending,
            joinMode: ParticipationJoinMode.request,
            restriction: const ReliabilityRestrictionNotice(
              decisionId: 'd-2',
              reason: 'Late withdrawals',
              appealable: true,
            ),
          ),
        ),
      );
      harness.participation.add(const ParticipationEvent.loaded());
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            participationStatus: 'pending',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Request sent'), findsOne);
      await tester.tap(find.widgetWithText(KezinButton, 'Appeal'));
      expect(appeals, ['d-2']);
    });

    testWidgets('a waitlisted viewer sees the position', (tester) async {
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            waitlistPosition: 3,
          ),
        ),
      );

      expect(find.text('You are on the waitlist, position 3'), findsOne);
    });

    testWidgets('a restriction that is not met shows it, no Join (AC3)', (
      tester,
    ) async {
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.restrictionNotMet,
          ),
        ),
      );

      expect(
        find.text('This event is not open to your profile: 18–35'),
        findsOne,
      );
      expect(find.byType(KezinButton), findsNothing);
    });

    testWidgets('a reliability restriction shows its reason and Appeal', (
      tester,
    ) async {
      when(() => harness.getMine(any())).thenAnswer(
        (_) async => Right(
          myParticipation(
            joinMode: ParticipationJoinMode.request,
            restriction: const ReliabilityRestrictionNotice(
              decisionId: 'd-1',
              reason: 'Attendance below 50%',
              appealable: true,
            ),
          ),
        ),
      );
      harness.participation.add(const ParticipationEvent.loaded());
      await pumpBar(
        tester,
        eventDetail(
          viewer: viewerState(joinAvailability: JoinAvailability.request),
        ),
      );
      await tester.pump();

      expect(
        find.text(
          "Joining this event needs the Organizer's approval. "
          'Attendance below 50%',
        ),
        findsOne,
      );
      await tester.tap(find.widgetWithText(KezinButton, 'Appeal'));
      expect(appeals, ['d-1']);
    });

    testWidgets('a full event refusal says so (BRQ-05 A9)', (tester) async {
      when(() => harness.join(any())).thenAnswer(
        (_) async => const Left(
          ParticipationFailure(
            reason: ParticipationFailureReason.eventFull,
            source: 't',
          ),
        ),
      );
      when(
        () => harness.getEventPage(any()),
      ).thenAnswer((_) async => Right(eventDetail(isFull: true)));
      await pumpBar(tester, joinable);

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('The event just filled up. You can join the waitlist.'),
        findsOne,
      );
    });

    testWidgets('no network: nothing was sent, with Retry', (tester) async {
      when(() => harness.join(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await pumpBar(tester, joinable);

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));
      await tester.pump();
      await tester.pump();

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('No connection. Nothing was sent.'), findsOne);
      expect(find.text('Retry'), findsOne);

      when(() => harness.join(any())).thenAnswer(
        (_) async => Right(
          JoinSucceeded(myParticipation(relation: ParticipationRelation.going)),
        ),
      );
      when(
        () => harness.getEventPage(any()),
      ).thenAnswer((_) async => Right(eventDetail()));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      verify(() => harness.join(any())).called(2);
    });

    testWidgets('a gender-restricted event asks privately, then joins', (
      tester,
    ) async {
      var calls = 0;
      when(() => harness.join(any())).thenAnswer((invocation) async {
        calls++;
        if (calls == 1) {
          return const Left(
            ParticipationFailure(
              reason: ParticipationFailureReason.genderNotDeclared,
              source: 't',
            ),
          );
        }
        return Right(
          JoinSucceeded(myParticipation(relation: ParticipationRelation.going)),
        );
      });
      when(
        () => harness.getEventPage(any()),
      ).thenAnswer((_) async => Right(eventDetail()));
      await pumpBar(tester, joinable);

      await tester.tap(find.widgetWithText(KezinButton, 'Join'));
      await tester.pumpAndSettle();
      expect(find.text('Which gender should we note?'), findsOne);
      expect(
        find.textContaining('never shown to anyone'),
        findsOne,
      );

      await tester.tap(find.text('Female'));
      await tester.pumpAndSettle();

      final captured = verify(() => harness.join(captureAny())).captured;
      expect((captured.last as JoinEventParams).gender, UserGender.female);
      expect(find.text('You are going'), findsOne);
    });
  });

  for (final locale in ['en', 'ru', 'kk']) {
    testWidgets('no forbidden word in $locale (BRQ-01 R14)', (tester) async {
      final texts = <String>[];
      final events = [
        eventDetail(),
        eventDetail(isFull: true),
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.restrictionNotMet,
          ),
        ),
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            participationStatus: 'pending',
          ),
        ),
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            waitlistPosition: 2,
          ),
        ),
        eventDetail(
          viewer: viewerState(
            joinAvailability: JoinAvailability.member,
            participationStatus: 'going',
          ),
        ),
      ];
      for (final event in events) {
        await pumpBar(tester, event, locale: locale);
        texts.addAll(
          tester
              .widgetList<Text>(find.byType(Text))
              .map((text) => text.data ?? ''),
        );
      }

      expect(texts.where((t) => t.isNotEmpty), isNotEmpty);
      expect(
        (_forbidden[locale] ?? RegExp('')).hasMatch(texts.join(' ')),
        isFalse,
      );
    });
  }
}
