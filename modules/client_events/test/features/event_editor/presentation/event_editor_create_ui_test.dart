// The event form in create mode (BRQ-04 S1, S4, S5, R1-R5, R12, A1, A2, A5,
// A18, A24, AC1-AC4, AC9, AC11, AC21, AC22; specs 105-1, 105-4): the draft
// the device keeps, the choice at the next open, validation, the checks
// before a first publication (phone, risk acknowledgment), the outcomes of a
// publication and the loading state of the Publish button.
import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_choice_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_form.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

import 'event_editor_test_support.dart';

const _noPhone = ClientViewer.signedIn(phoneVerified: false);
const _noOrganizerAck = ClientViewer.signedIn(organizerRiskAcknowledged: false);
const _suspended = ClientViewer.suspended(
  reason: 'Spam events',
  appealCaseId: 'case-7',
);
const _suspendedNoAppeal = ClientViewer.suspended(reason: 'Spam events');
const _banned = ClientViewer.banned(reason: 'Repeated violations');

/// What the form shows for each way in (BRQ-04 S1.1, A18, AC22).
List<ShownWhen<bool>> _entryMatrix(ClientEventsLocalizations l10n) => [
  ShownWhen(
    '"Continue draft" and "New event"',
    brq: 'BRQ-04 S1.1, A18, AC22',
    when: {true},
    finder: () => find.byType(EventEditorChoiceView),
  ),
  ShownWhen(
    'the form',
    brq: 'BRQ-04 S1.2',
    when: {false},
    finder: () => find.byType(EventEditorForm),
  ),
  ShownWhen(
    'Publish',
    brq: 'BRQ-04 S1.4',
    when: {false},
    finder: () => buttonLabelled(l10n.eventEditorPublish),
  ),
];

void main() {
  group('opening the form (BRQ-04 S1.1, R12, A18, AC21, AC22)', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final hasDraft in [false, true]) {
        testWidgets(
          '${hasDraft ? 'with a kept draft' : 'without a draft'} in ${locale.languageCode}',
          (tester) async {
            await pumpEditor(
              tester,
              viewer: member,
              locale: locale,
              draft: hasDraft ? readyDraft() : null,
            );
            final l10n = await l10nFor(locale);
            expectShownWhen(_entryMatrix(l10n), hasDraft);
            if (hasDraft) {
              expect(
                buttonLabelled(l10n.eventEditorContinueDraft),
                findsOneWidget,
              );
              expect(buttonLabelled(l10n.eventEditorNewEvent), findsOneWidget);
              expect(
                buttonLabelled(l10n.eventEditorPublish),
                findsNothing,
                reason: 'nothing is published before the choice',
              );
            }
          },
        );
      }
    }

    testWidgets('"Continue draft" opens the form with the kept values', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, draft: readyDraft());
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      expect(find.byType(EventEditorForm), findsOneWidget);
      expect(find.text(readyDraft().title), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorPublish), findsOneWidget);
    });

    testWidgets('"New event" forgets the kept draft and opens an empty form', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, draft: readyDraft());
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorNewEvent));
      expect(find.byType(EventEditorForm), findsOneWidget);
      expect(find.text(readyDraft().title), findsNothing);
      expect(await keptDraft(), isNull);
    });

    testWidgets("another account's draft is never offered (R12)", (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: stranger,
        beforePump: () => keepDraft(readyDraft(), ownerId: 'user-1'),
      );
      expect(find.byType(EventEditorChoiceView), findsNothing);
      expect(find.byType(EventEditorForm), findsOneWidget);
      expect(find.text(readyDraft().title), findsNothing);
    });

    testWidgets('closing the form keeps the draft and goes back (R16, AC21)', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, draft: readyDraft());
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await tapAndSettle(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is KezinIconButton && w.semanticLabel == l10n.eventEditorClose,
        ),
      );
      expect(find.byType(EventEditorForm), findsNothing);
      expect(await keptDraft(), isNotNull);
    });

    testWidgets('typing keeps the draft on the device at once (A18)', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Board games night');
      final draft = await keptDraft();
      expect(draft?.title, 'Board games night');
    });
  });

  group('validation (BRQ-04 R2-R5, A2, A5, AC2, AC3)', () {
    testWidgets('Publish on an empty form shows every empty required field and '
        'sends nothing; the draft stays', (tester) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(find.text(l10n.eventEditorErrorRequired), findsWidgets);
      expect(find.text(l10n.eventEditorErrorVisibility), findsOneWidget);
      expect(find.text(l10n.eventEditorPublishFixFields), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
      );
    });

    testWidgets('an invalid title, capacity and end time show their errors at '
        'once and block Publish (AC2, AC3)', (tester) async {
      final start = DateTime.now().toUtc().add(const Duration(days: 5));
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(
          title: 'abc',
          capacity: 1,
          startAt: start,
          endAt: start.subtract(const Duration(hours: 1)),
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      expect(find.text(l10n.eventEditorErrorLength(5, 80)), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorCapacity), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorEndBeforeStart), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
      );
      expect(await keptDraft(), isNotNull);
    });

    testWidgets('a Public event for 2 people on Open switches to approval and '
        'says why (A5, AC3)', (tester) async {
      await pumpEditor(tester, viewer: member, draft: readyDraft());
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      expect(find.text(l10n.eventEditorJoinAdjusted), findsNothing);
      await typeInto(tester, l10n.eventEditorCapacityLabel, '2');
      expect(find.text(l10n.eventEditorJoinAdjusted), findsOneWidget);
      expect((await keptDraft())?.joinPolicy, DraftJoinPolicy.approval);
    });
  });

  group(
    'who may publish (BRQ-04 R1, A24; BRQ-01 before a first publication)',
    () {
      testWidgets(
        'a verified account that acknowledged the risks publishes with '
        'no prompt',
        (tester) async {
          final shell = await pumpEditor(
            tester,
            viewer: member,
            draft: readyDraft(visibility: DraftVisibility.private),
          );
          final l10n = await l10nFor(const Locale('en'));
          await tapAndSettle(
            tester,
            buttonLabelled(l10n.eventEditorContinueDraft),
          );
          await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
          expect(shell.phoneVerificationPrompts, 0);
          expect(shell.riskAcknowledgmentPrompts, isEmpty);
          expect(serverEvents.created, hasLength(1));
        },
      );

      testWidgets('an unverified phone is asked first, then the event is '
          'published', (tester) async {
        final shell = await pumpEditor(
          tester,
          viewer: _noPhone,
          draft: readyDraft(visibility: DraftVisibility.private),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorContinueDraft),
        );
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
        expect(shell.phoneVerificationPrompts, 1);
        expect(serverEvents.created, hasLength(1));
      });

      testWidgets('backing out of the phone check ends quietly: no request, no '
          'message, the draft is kept (BRQ-01 A21)', (tester) async {
        final shell = await pumpEditor(
          tester,
          viewer: _noPhone,
          draft: readyDraft(visibility: DraftVisibility.private),
        );
        shell.phoneVerificationAnswer = false;
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorContinueDraft),
        );
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
        expect(shell.phoneVerificationPrompts, 1);
        expect(
          FakeCallControl.instance.calls(
            FakeEventPublishRemoteDataSource.createOp,
          ),
          0,
        );
        expect(find.byType(SnackBar), findsNothing);
        expect(await keptDraft(), isNotNull);
      });

      testWidgets('the organizer risk acknowledgment is asked before the first '
          'publication', (tester) async {
        final shell = await pumpEditor(
          tester,
          viewer: _noOrganizerAck,
          draft: readyDraft(visibility: DraftVisibility.private),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorContinueDraft),
        );
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
        expect(shell.riskAcknowledgmentPrompts, [AcknowledgmentKind.organizer]);
        expect(serverEvents.created, hasLength(1));
      });

      testWidgets('declining the acknowledgment sends nothing', (tester) async {
        final shell = await pumpEditor(
          tester,
          viewer: _noOrganizerAck,
          draft: readyDraft(visibility: DraftVisibility.private),
        );
        shell.riskAcknowledgmentAnswer = false;
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorContinueDraft),
        );
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
        expect(
          FakeCallControl.instance.calls(
            FakeEventPublishRemoteDataSource.createOp,
          ),
          0,
        );
        expect(await keptDraft(), isNotNull);
      });

      for (final viewer in [_suspended, _banned, _suspendedNoAppeal]) {
        testWidgets('${viewer.status.name} account '
            '${viewer.appealCaseId == null ? 'without' : 'with'} an appeal: '
            'the form opens, Publish says why it is refused (A24)', (
          tester,
        ) async {
          final shell = await pumpEditor(
            tester,
            viewer: viewer,
            draft: readyDraft(visibility: DraftVisibility.private),
          );
          final l10n = await l10nFor(const Locale('en'));
          await tapAndSettle(
            tester,
            buttonLabelled(l10n.eventEditorContinueDraft),
          );
          expect(find.byType(EventEditorForm), findsOneWidget);
          await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
          expect(find.text(l10n.eventEditorRestrictedTitle), findsOneWidget);
          expect(find.text(viewer.restrictionReason ?? ''), findsOneWidget);
          expect(serverEvents.created, isEmpty);
          expect(await keptDraft(), isNotNull);
          final appeal = buttonLabelled(l10n.eventEditorRestrictedAppeal);
          if (viewer.appealCaseId == null) {
            expect(appeal, findsNothing);
            expect(
              buttonLabelled(l10n.eventEditorRestrictedClose),
              findsOneWidget,
            );
          } else {
            expect(appeal, findsOneWidget);
            await tapAndSettle(tester, appeal);
            expect(
              shell.pushedPaths.any((path) => path.contains('case-7')),
              isTrue,
            );
          }
        });
      }

      testWidgets('a guest who reaches the form gets a refusal and keeps the '
          'draft (the sign-in wall of the route is the app guard\'s)', (
        tester,
      ) async {
        await pumpEditor(
          tester,
          viewer: ClientViewer.guest,
          beforePump: () => keepDraft(readyDraft(), ownerId: ''),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorContinueDraft),
        );
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
        expect(serverEvents.created, isEmpty);
      });
    },
  );

  group('what a publication ends with (BRQ-04 S1.5, S4, S5, A12, A13, AC1, AC9, AC11)', () {
    Future<ClientTestRouter> publishWith(
      WidgetTester tester, {
      required EventDraft draft,
      Locale locale = const Locale('en'),
      void Function()? beforePublish,
    }) async {
      final shell = await pumpEditor(
        tester,
        viewer: member,
        draft: draft,
        locale: locale,
      );
      beforePublish?.call();
      final l10n = await l10nFor(locale);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      return shell;
    }

    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('a Private event is Published and its page opens in '
          '${locale.languageCode} (AC1)', (tester) async {
        final shell = await publishWith(
          tester,
          draft: readyDraft(visibility: DraftVisibility.private),
          locale: locale,
        );
        final l10n = await l10nFor(locale);
        expect(find.text(l10n.eventEditorPublished), findsOneWidget);
        final created = serverEvents.created.single;
        expect(created.state, 'published');
        expect(
          shell.pushedPaths,
          contains(ClientEventsPaths.eventPageOf(created.id)),
        );
        expect(
          await keptDraft(),
          isNull,
          reason: 'the draft goes once accepted',
        );
      });

      testWidgets('a Public event goes Under review in the pilot in '
          '${locale.languageCode} (S4, AC9)', (tester) async {
        final shell = await publishWith(
          tester,
          draft: readyDraft(),
          locale: locale,
        );
        final l10n = await l10nFor(locale);
        expect(find.text(l10n.eventEditorUnderReview), findsOneWidget);
        expect(find.text(l10n.eventEditorPublished), findsNothing);
        expect(serverEvents.created.single.state, 'under_review');
        expect(
          shell.pushedPaths,
          contains(
            ClientEventsPaths.eventPageOf(serverEvents.created.single.id),
          ),
        );
      });
    }

    testWidgets('a Public event is Published once the pilot review is off (S1 '
        'step 5, A14)', (tester) async {
      await publishWith(
        tester,
        draft: readyDraft(),
        beforePublish: () =>
            sl<FakeEventPublishRemoteDataSource>().pilot = false,
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventEditorPublished), findsOneWidget);
      expect(serverEvents.created.single.state, 'published');
    });

    testWidgets('a clear stop-word match refuses publication citing rule P19 '
        'and keeps the draft (S5.2, AC11)', (tester) async {
      await publishWith(
        tester,
        draft: readyDraft(title: 'Escort evening for two'),
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventEditorProhibitedTitle), findsOneWidget);
      expect(find.textContaining('P19'), findsOneWidget);
      expect(serverEvents.created, isEmpty);
      expect(await keptDraft(), isNotNull);
      await tapAndSettle(
        tester,
        buttonLabelled(l10n.eventEditorProhibitedEdit),
      );
      expect(find.text(l10n.eventEditorProhibitedTitle), findsNothing);
      expect(find.byType(EventEditorForm), findsOneWidget);
    });

    testWidgets('a failed publication says so and keeps the draft (A2)', (
      tester,
    ) async {
      await publishWith(
        tester,
        draft: readyDraft(),
        beforePublish: () => FakeCallControl.instance.failNext(
          FakeEventPublishRemoteDataSource.createOp,
        ),
      );
      expect(find.byType(SnackBar), findsOneWidget);
      expect(serverEvents.created, isEmpty);
      expect(await keptDraft(), isNotNull);
      expect(find.byType(EventEditorForm), findsOneWidget);
    });

    testWidgets('offline: the same, and the draft can be published again', (
      tester,
    ) async {
      await publishWith(
        tester,
        draft: readyDraft(visibility: DraftVisibility.private),
        beforePublish: () => FakeCallControl.instance.failNextOffline(
          FakeEventPublishRemoteDataSource.createOp,
        ),
      );
      expect(serverEvents.created, isEmpty);
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(serverEvents.created, hasLength(1));
    });

    testWidgets('a retry after a failed publication never duplicates the '
        'event (client draft id)', (tester) async {
      await publishWith(
        tester,
        draft: readyDraft(visibility: DraftVisibility.private),
        beforePublish: () => FakeCallControl.instance.failNext(
          FakeEventPublishRemoteDataSource.createOp,
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(serverEvents.created, hasLength(1));
    });
  });

  group('loading shows on the Publish button alone', () {
    Future<void> openReady(WidgetTester tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(visibility: DraftVisibility.private),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
    }

    testWidgets('a publication that succeeds', (tester) async {
      await openReady(tester);
      final l10n = await l10nFor(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventEditorPublish),
        operation: FakeEventPublishRemoteDataSource.createOp,
      );
    });

    testWidgets('a publication that fails', (tester) async {
      await openReady(tester);
      final l10n = await l10nFor(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventEditorPublish),
        operation: FakeEventPublishRemoteDataSource.createOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });
  });

  group('layout', () {
    testClientLayouts('the empty form', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: clientEventsOrganizerRoutes,
        path: '/create-event',
      );
      expect(find.byType(EventEditorForm), findsOneWidget);
    });

    testClientLayouts('a long draft with errors after Publish', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      await keepDraft(
        readyDraft(
          title: 'Өте ұзын атаулы кездесу: таудағы серуен және шай ішу ' * 2,
          description: 'Өте ұзын сипаттама ' * 20,
        ),
      );
      await layout.pump(
        tester,
        routes: clientEventsOrganizerRoutes,
        path: '/create-event',
      );
      final l10n = await l10nFor(layout.locale);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(find.byType(EventEditorForm), findsOneWidget);
    });
  });
}
