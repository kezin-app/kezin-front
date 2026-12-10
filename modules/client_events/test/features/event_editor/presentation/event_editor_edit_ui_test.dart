// The event form in edit and duplicate mode (BRQ-04 S2, S6, S8, R8, A9, A16,
// AC5, AC6, AC14; specs 105-5, 105-7): who may open it, what an event status
// lets the organizer save, the notice before a change of date, time or place,
// the server refusals, and the loading state of Save.
import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_form.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;

import 'event_editor_test_support.dart';

const _editQuery = '?eventId=e-1';

FakeOrganizerEvent _own(
  FakeOrganizerEvents events, {
  String state = 'published',
  String type = 'public',
  DateTime? startAt,
  int joined = 0,
  String title = 'Sunday hike in Kok-Zhailau',
}) {
  final start = startAt ?? DateTime.now().toUtc().add(const Duration(days: 5));
  final event = events.seed(
    authorId: 'user-1',
    state: state,
    type: type,
    startAt: start,
    endAt: start.add(const Duration(hours: 3)),
    title: title,
  );
  for (var i = 0; i < joined; i++) {
    event.roster.add(FakeOrganizerPerson(id: 'p-$i', name: 'Guest $i'));
  }
  return event;
}

Finder _saveButton(ClientEventsLocalizations l10n) =>
    buttonLabelled(l10n.eventEditorSave);

/// Who gets the edit form of an own event: the organizer only. The server
/// answers the organizer view to the organizer (BRQ-04 4.2: edit own events);
/// anyone else, and a guest, gets a refusal, so the load-failed state shows
/// and nothing of the event is in the tree.
List<ShownWhen<ClientViewer>> _viewerMatrix(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'the edit form',
    brq: 'BRQ-04 S2, 4.2',
    when: {member},
    finder: () => find.byType(EventEditorForm),
  ),
  ShownWhen(
    'the event title in the form',
    brq: 'BRQ-04 S2.1, 4.2',
    when: {member},
    finder: () => find.text('Sunday hike in Kok-Zhailau'),
  ),
  ShownWhen(
    'Save',
    brq: 'BRQ-04 S2.1',
    when: {member},
    finder: () => _saveButton(l10n),
  ),
  ShownWhen(
    'the load-failed state',
    brq: 'BRQ-04 4.2 (the organizer view is the organizer\'s)',
    when: {stranger, ClientViewer.guest},
    finder: () => find.text(l10n.eventEditLoadErrorTitle),
  ),
  ShownWhen(
    'Publish (a creation action)',
    brq: 'BRQ-04 S1 vs S2',
    when: {},
    finder: () => buttonLabelled(l10n.eventEditorPublish),
  ),
];

void main() {
  group('who may edit (BRQ-04 S2, 4.2)', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final viewer in [member, stranger, ClientViewer.guest]) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pumpEditor(
            tester,
            viewer: viewer,
            query: _editQuery,
            locale: locale,
            seed: (events) => _own(events),
          );
          final l10n = await l10nFor(locale);
          expectShownWhen(_viewerMatrix(l10n), viewer);
        });
      }
    }

    testWidgets('the type of a published event cannot change (BRQ-04 4.7)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final select = tester.widget<KezinSelectField<DraftVisibility>>(
        find.byType(KezinSelectField<DraftVisibility>),
      );
      expect(select.availability, KezinFieldAvailability.readOnly);
    });

    testWidgets('a phone that is not verified does not hide an own event '
        'from its organizer', (tester) async {
      await pumpEditor(
        tester,
        viewer: const ClientViewer.signedIn(phoneVerified: false),
        query: _editQuery,
        seed: (events) => _own(events),
      );
      expect(find.byType(EventEditorForm), findsOneWidget);
    });
  });

  group(
    'what each event status lets the organizer save (BRQ-04 S2, 4.6, A16)',
    () {
      final editable = ['published', 'under_review', 'hidden'];
      for (final state in editable) {
        testWidgets('$state: Save changes the event', (tester) async {
          await pumpEditor(
            tester,
            viewer: member,
            query: _editQuery,
            seed: (events) => _own(events, state: state),
          );
          final l10n = await l10nFor(const Locale('en'));
          await typeInto(tester, l10n.eventEditorCapacityLabel, '12');
          await tapAndSettle(tester, _saveButton(l10n));
          expect(find.text(l10n.eventEditorSaved), findsOneWidget);
          expect(serverEvents.find('e-1')?.capacity, 12);
        });
      }

      testWidgets('cancelled: Save is refused, the form stays and the event is '
          'unchanged (4.6: terminal)', (tester) async {
        await pumpEditor(
          tester,
          viewer: member,
          query: _editQuery,
          seed: (events) => _own(events, state: 'cancelled'),
        );
        final l10n = await l10nFor(const Locale('en'));
        await typeInto(tester, l10n.eventEditorCapacityLabel, '12');
        await tapAndSettle(tester, _saveButton(l10n));
        expect(find.text(l10n.eventEditErrorNotEditable), findsOneWidget);
        expect(find.byType(EventEditorForm), findsOneWidget);
        expect(serverEvents.find('e-1')?.capacity, 10);
      });

      // BRQ-04 says only that Completed is terminal and gives the author no
      // action on a started event (S8 lists Published or Under review); the
      // form is opened by path here. Pinned: nothing changes on the server and
      // the form stays with a message; which message is not specified (gap).
      final past = {
        'completed': (
          state: 'completed',
          start: DateTime.now().toUtc().subtract(const Duration(days: 3)),
        ),
        'started': (
          state: 'published',
          start: DateTime.now().toUtc().subtract(const Duration(hours: 1)),
        ),
      };
      for (final entry in past.entries) {
        testWidgets('${entry.key}: Save changes nothing and the form stays', (
          tester,
        ) async {
          await pumpEditor(
            tester,
            viewer: member,
            query: _editQuery,
            seed: (events) => _own(
              events,
              state: entry.value.state,
              startAt: entry.value.start,
            ),
          );
          final l10n = await l10nFor(const Locale('en'));
          await typeInto(tester, l10n.eventEditorCapacityLabel, '12');
          await tapAndSettle(tester, _saveButton(l10n));
          expect(find.byType(EventEditorForm), findsOneWidget);
          expect(serverEvents.find('e-1')?.capacity, 10);
          expect(find.byType(SnackBar), findsOneWidget);
        });
      }
    },
  );

  group('saving (BRQ-04 S2, R8, A9, A16, AC5, AC6)', () {
    testWidgets('a new title and description are sent and kept (S2.3)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Moonlight hike');
      await typeInto(
        tester,
        l10n.eventEditorDescriptionLabel,
        'A calm night walk with tea and stories at the top.',
      );
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditorSaved), findsOneWidget);
      final event = serverEvents.find('e-1');
      expect(event?.title, 'Moonlight hike');
      expect(
        event?.description,
        'A calm night walk with tea and stories at the top.',
      );
    });

    testWidgets('a capacity change alone saves at once, with no notice', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events, joined: 2),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorCapacityLabel, '12');
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditNoticeTitle), findsNothing);
      expect(find.text(l10n.eventEditorSaved), findsOneWidget);
    });

    testWidgets('capacity below the joined count is refused with the reason '
        'and the form stays (A9, AC6)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events, joined: 8),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorCapacityLabel, '6');
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditErrorCapacity), findsOneWidget);
      expect(find.byType(EventEditorForm), findsOneWidget);
      expect(serverEvents.find('e-1')?.capacity, 10);
    });

    testWidgets('a restriction added after people joined is refused with the '
        'reason (A9)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events, joined: 2),
      );
      final l10n = await l10nFor(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeEventEditRemoteDataSource.updateOp,
        statusCode: 409,
        errorCode: 'EVENT_RESTRICTION_AFTER_JOIN',
      );
      await typeInto(tester, l10n.eventEditorCapacityLabel, '12');
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditErrorRestriction), findsOneWidget);
      expect(find.byType(EventEditorForm), findsOneWidget);
    });

    testWidgets('a new text that matches a stop word hides the event until it '
        'is reviewed and says so (A16)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Partner dance night');
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditorSavedHidden), findsOneWidget);
      expect(serverEvents.find('e-1')?.state, 'hidden');
    });

    testWidgets('a clear stop-word match refuses the save citing rule P19 '
        '(S5.2)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(
        tester,
        l10n.eventEditorTitleLabel,
        'Escort evening for two',
      );
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditorProhibitedTitle), findsOneWidget);
      expect(find.textContaining('P19'), findsOneWidget);
      expect(serverEvents.find('e-1')?.title, 'Sunday hike in Kok-Zhailau');
    });

    testWidgets('an invalid field shows its error and sends nothing', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'abc');
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.text(l10n.eventEditorErrorLength(5, 80)), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(FakeEventEditRemoteDataSource.updateOp),
        0,
      );
    });

    testWidgets('editing never touches the draft kept on the device (D3)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        draft: readyDraft(title: 'A kept draft title'),
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Moonlight hike');
      await tapAndSettle(tester, _saveButton(l10n));
      expect((await keptDraft())?.title, 'A kept draft title');
    });

    testWidgets('closing the form without saving changes nothing', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Moonlight hike');
      await tapAndSettle(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is KezinIconButton && w.semanticLabel == l10n.eventEditorClose,
        ),
      );
      expect(find.byType(EventEditorForm), findsNothing);
      expect(
        FakeCallControl.instance.calls(FakeEventEditRemoteDataSource.updateOp),
        0,
      );
      expect(serverEvents.find('e-1')?.title, 'Sunday hike in Kok-Zhailau');
    });
  });

  group(
    'a change of place tells participants first (BRQ-04 S2.2, R8, AC5)',
    () {
      Future<ClientTestRouter> changeAddress(WidgetTester tester) async {
        final shell = await pumpEditor(
          tester,
          viewer: member,
          query: _editQuery,
          seed: (events) => _own(events, joined: 2),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventEditorLocationChange),
        );
        await tapAndSettle(tester, find.text(l10n.eventPlaceTabAddress));
        await typeInto(tester, l10n.eventPlaceAddressLabel, 'Dostyk');
        await tester.pump(const Duration(seconds: 1));
        await settleClient(tester);
        await tapAndSettle(tester, find.text('Dostyk Avenue 5'));
        return shell;
      }

      testWidgets('Keep editing sends nothing', (tester) async {
        await changeAddress(tester);
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, _saveButton(l10n));
        expect(find.text(l10n.eventEditNoticeTitle), findsOneWidget);
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditNoticeKeep));
        expect(find.text(l10n.eventEditNoticeTitle), findsNothing);
        expect(
          FakeCallControl.instance.calls(
            FakeEventEditRemoteDataSource.updateOp,
          ),
          0,
        );
        expect(find.byType(EventEditorForm), findsOneWidget);
      });

      testWidgets('Save changes saves and the participants are notified', (
        tester,
      ) async {
        await changeAddress(tester);
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, _saveButton(l10n));
        await tapAndSettle(tester, buttonLabelled(l10n.eventEditNoticeConfirm));
        expect(find.text(l10n.eventEditorSaved), findsOneWidget);
        expect(serverEvents.find('e-1')?.address, 'Dostyk Avenue 5, Almaty');
      });
    },
  );

  group('loading shows on the Save button alone', () {
    for (final failure in [false, true]) {
      testWidgets(failure ? 'a save that fails' : 'a save that succeeds', (
        tester,
      ) async {
        await pumpEditor(
          tester,
          viewer: member,
          query: _editQuery,
          seed: (events) => _own(events),
        );
        final l10n = await l10nFor(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: _saveButton(l10n),
          operation: FakeEventEditRemoteDataSource.updateOp,
          failWith: failure
              ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
              : null,
        );
      });
    }

    testWidgets('the Retry of a form that did not load', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: _editQuery,
        seed: (events) => _own(events),
        beforePump: () async => FakeCallControl.instance.failNextOffline(
          FakeEventEditRemoteDataSource.getOp,
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventEditLoadErrorTitle), findsOneWidget);
      expect(find.byType(EventEditorForm), findsNothing);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventEditLoadRetry),
        operation: FakeEventEditRemoteDataSource.getOp,
      );
      expect(find.byType(EventEditorForm), findsOneWidget);
    });
  });

  group('duplicate (BRQ-04 S6, A22, AC14)', () {
    const duplicateQuery = '?duplicateOf=e-1';

    testWidgets('an own event opens as a new draft with its values and no '
        'dates, replacing the kept draft', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: duplicateQuery,
        draft: readyDraft(title: 'An older draft'),
        seed: (events) => _own(events, joined: 3, state: 'completed'),
      );
      final l10n = await l10nFor(const Locale('en'));
      expect(find.byType(EventEditorForm), findsOneWidget);
      expect(find.text('Sunday hike in Kok-Zhailau'), findsOneWidget);
      final copy = await keptDraft();
      expect(copy?.title, 'Sunday hike in Kok-Zhailau');
      expect(copy?.startAt, isNull);
      expect(copy?.endAt, isNull);
      expect(copy?.capacity, 10);
      // The copy is a creation: Publish, not Save; participants are not copied.
      expect(buttonLabelled(l10n.eventEditorPublish), findsOneWidget);
      expect(_saveButton(l10n), findsNothing);
    });

    testWidgets('Publish refuses until the dates are set (AC14)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: duplicateQuery,
        seed: (events) => _own(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(find.text(l10n.eventEditorErrorRequired), findsWidgets);
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
      );
    });

    for (final viewer in [stranger, ClientViewer.guest]) {
      testWidgets("another person's event cannot be duplicated: "
          '${viewer.label} gets the load-failed state', (tester) async {
        await pumpEditor(
          tester,
          viewer: viewer,
          query: duplicateQuery,
          seed: (events) => _own(events),
        );
        final l10n = await l10nFor(const Locale('en'));
        expect(find.text(l10n.eventEditLoadErrorTitle), findsOneWidget);
        expect(find.byType(EventEditorForm), findsNothing);
        expect(await keptDraft(ownerId: viewer.userId ?? ''), isNull);
      });
    }
  });

  group('layout', () {
    testClientLayouts('the edit form of an event with long texts', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      _own(
        serverEvents,
        title:
            'Өте ұзын атаулы кездесу: таудағы серуен және шай ішу және әңгіме',
      );
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(shell.root.pushPath('/create-event$_editQuery'));
      await settleClient(tester);
      final l10n = await l10nFor(layout.locale);
      expect(find.byType(EventEditorForm), findsOneWidget);
      await tapAndSettle(tester, _saveButton(l10n));
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
