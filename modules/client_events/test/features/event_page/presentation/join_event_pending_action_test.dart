import 'package:auto_route/auto_route.dart';
import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/navigation/join_event_pending_action.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/event_page_fixtures.dart';
import '../support/participation_harness.dart';

class MockStackRouter extends Mock implements StackRouter {}

void main() {
  usePackageAssets();

  late MockJoin join;
  late MockJoinWaitlist joinWaitlist;
  late MockGate gate;
  late MockStackRouter router;
  late BuildContext context;

  setUpAll(ParticipationHarness.registerFallbacks);

  setUp(() async {
    join = MockJoin();
    joinWaitlist = MockJoinWaitlist();
    gate = MockGate();
    router = MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    // The guest's copy of the page, underneath the sign-in flow, closes first.
    when(() => router.removeWhere(any())).thenReturn(false);
    await GetIt.instance.reset();
    GetIt.instance
      ..registerSingleton<JoinEventUseCase>(join)
      ..registerSingleton<JoinWaitlistUseCase>(joinWaitlist);
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: RepositoryProvider<BeforeFirstJoinGate>.value(
          value: gate,
          child: MaterialApp(
            theme: KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientEventsLocalizations.delegate,
              DesignSystemLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientEventsLocalizations.supportedLocales,
            home: Builder(
              builder: (builderContext) {
                context = builderContext;
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
  }

  const action = PendingAction(type: 'join', eventId: 'e-1');
  final handler = joinEventPendingAction();

  testWidgets('is a sentence part, not a sentence', (tester) async {
    await pumpApp(tester);

    final label = handler.label(context);

    expect(label, 'joining this event');
    expect(label, isNot(endsWith('.')));
  });

  testWidgets('joins, then opens the same event page', (tester) async {
    when(() => join(any())).thenAnswer(
      (_) async => Right(
        JoinSucceeded(myParticipation(relation: ParticipationRelation.going)),
      ),
    );
    await pumpApp(tester);

    await handler.run(context, action);

    final params =
        verify(() => join(captureAny())).captured.single as JoinEventParams;
    expect(params.eventId, 'e-1');
    expect(params.gate, gate);
    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('a refusal still opens the page, which shows the state', (
    tester,
  ) async {
    when(() => join(any())).thenAnswer(
      (_) async => const Left(
        ParticipationFailure(
          reason: ParticipationFailureReason.restrictionNotMet,
          source: 't',
        ),
      ),
    );
    await pumpApp(tester);

    await handler.run(context, action);

    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('a person who backs out of the gate still lands on the page', (
    tester,
  ) async {
    when(
      () => join(any()),
    ).thenAnswer((_) async => const Right(JoinDeclined()));
    await pumpApp(tester);

    await handler.run(context, action);

    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('a failure that never reached the server is reported', (
    tester,
  ) async {
    when(() => join(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await pumpApp(tester);

    await expectLater(handler.run(context, action), throwsStateError);

    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('a full event offers the waitlist, no seat is taken (A3)', (
    tester,
  ) async {
    when(() => join(any())).thenAnswer(
      (_) async => const Left(
        ParticipationFailure(
          reason: ParticipationFailureReason.eventFull,
          source: 't',
        ),
      ),
    );
    when(() => joinWaitlist(any())).thenAnswer(
      (_) async => Right(
        JoinSucceeded(
          myParticipation(
            relation: ParticipationRelation.waitlisted,
            waitlistPosition: 1,
          ),
        ),
      ),
    );
    await pumpApp(tester);

    final run = handler.run(context, action);
    await tester.pumpAndSettle();
    expect(find.text('The event is full. Join the waitlist?'), findsOne);
    await tester.tap(find.text('Join waitlist'));
    await tester.pumpAndSettle();
    await run;

    verify(() => join(any())).called(1);
    verify(() => joinWaitlist(any())).called(1);
    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('declining the waitlist offer joins nothing', (tester) async {
    when(() => join(any())).thenAnswer(
      (_) async => const Left(
        ParticipationFailure(
          reason: ParticipationFailureReason.eventFull,
          source: 't',
        ),
      ),
    );
    await pumpApp(tester);

    final run = handler.run(context, action);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await run;

    verifyNever(() => joinWaitlist(any()));
    verify(
      () => router.pushPath<Object?>(ClientEventsPaths.eventPageOf('e-1')),
    ).called(1);
  });

  testWidgets('an action without an event does nothing', (tester) async {
    await pumpApp(tester);

    await handler.run(context, const PendingAction(type: 'join'));

    verifyNever(() => join(any()));
    verifyNever(() => router.pushPath<Object?>(any()));
  });
}
