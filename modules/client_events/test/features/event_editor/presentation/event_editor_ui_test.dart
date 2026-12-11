// The event editor (BRQ-04 S1, S2, S6, R17-R23): the page that looks like
// the event page, its block states, ⊕ with and without a device Draft,
// Publish with errors, the edit and duplicate modes, offline and the result
// of a publication. The real screen on the module's routes, over fakes.
import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_published_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_view.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'event_editor_test_support.dart';

const _ru = Locale('ru');

FakeOrganizerEvent _own(
  FakeOrganizerEvents events, {
  DateTime? startAt,
  int joined = 0,
}) {
  final start = startAt ?? DateTime.now().toUtc().add(const Duration(days: 5));
  final event = events.seed(
    authorId: 'user-1',
    startAt: start,
    endAt: start.add(const Duration(hours: 3)),
  );
  for (var i = 0; i < joined; i++) {
    event.roster.add(FakeOrganizerPerson(id: 'p-$i', name: 'Guest $i'));
  }
  return event;
}

Finder _publish(ClientEventsLocalizations l10n) =>
    buttonLabelled(l10n.eventEditorPublish);

KezinButton _button(WidgetTester tester, Finder finder) =>
    tester.widget<KezinButton>(finder);

void main() {
  group('a new event (S1, R21, R22)', () {
    for (final locale in const [Locale('en'), _ru, Locale('kk')]) {
      testWidgets('⊕ without a Draft opens the empty editor in '
          '${locale.languageCode}', (tester) async {
        await pumpEditor(tester, viewer: member, locale: locale);
        final l10n = await l10nFor(locale);

        expect(find.byType(EventEditorView), findsOneWidget);
        expect(find.text(l10n.eventEditorTitle), findsOneWidget);
        expect(find.text(l10n.eventEditorTitlePlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorCategoryMissing), findsOneWidget);
        // No type is chosen for the Organizer (R21, AC27).
        expect(find.text(l10n.eventEditorTypeMissing), findsOneWidget);
        expect(find.text(l10n.eventEditorWhenPlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorWherePlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorPeoplePlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorExtrasPlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorAboutPlaceholder), findsOneWidget);
        expect(find.text(l10n.eventEditorPhotosPrompt), findsOneWidget);
        // The language of the app is the language of the event (R17, AC23).
        final language = switch (locale.languageCode) {
          'ru' => l10n.eventPageLanguageRu,
          'kk' => l10n.eventPageLanguageKk,
          _ => l10n.eventPageLanguageEn,
        };
        expect(find.text(l10n.eventPageLanguages(language)), findsOneWidget);
        // Type, title, category, description, when, where, capacity (R20).
        expect(find.text(l10n.eventEditorRemaining(7)), findsOneWidget);
        expect(_publish(l10n), findsOneWidget);
        expect(buttonLabelled(l10n.eventEditorSave), findsNothing);
      });
    }

    testWidgets('the Organizer row shows the signed-in user', (tester) async {
      await pumpEditor(tester, viewer: member);
      final l10n = await l10nFor(const Locale('en'));

      expect(
        find.text(l10n.eventPageOrganizerNameRole('Bakha E.')),
        findsOneWidget,
      );
    });

    testWidgets('«Отмена» closes the editor and keeps what was entered '
        '(AC21)', (tester) async {
      final shell = await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);

      await tapAndSettle(tester, find.text(l10n.eventEditorAdd).first);
      await typeInto(tester, l10n.eventEditorTitleLabel, 'Поход в горы');
      await tester.tapAt(const Offset(20, 80));
      await settleClient(tester);
      await tapAndSettle(tester, find.text(l10n.eventEditorCancel));

      expect(find.byType(EventEditorView), findsNothing);
      expect(shell.root.currentPath, '/base');
      expect((await keptDraft())?.title, 'Поход в горы');
    });
  });

  group('⊕ with a Draft on the device (AC22, A18)', () {
    testWidgets('«Продолжить черновик» opens it and says it is restored', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);

      expect(find.text(l10n.eventEditorDraftOfferTitle), findsOneWidget);
      expect(find.byType(EventEditorView), findsNothing);
      expect(find.text(l10n.eventEditorLoadingTitle), findsNothing);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      expect(find.byType(EventEditorView), findsOneWidget);
      expect(find.text(readyDraft().title), findsOneWidget);
      expect(find.text(l10n.eventEditorDraftRestored), findsOneWidget);
      // Nothing is left to fill in: no counter (AC26).
      expect(find.textContaining('Осталось заполнить'), findsNothing);
    });

    testWidgets('«Начать заново» deletes the Draft after a confirmation', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      await tester.tap(find.text(l10n.eventEditorStartOver));
      await settleClient(tester);
      expect(find.text(l10n.eventEditorDeleteDraftTitle), findsOneWidget);
      expect(await keptDraft(), isNotNull);

      await tapAndSettle(
        tester,
        buttonLabelled(l10n.eventEditorDeleteDraftConfirm),
      );

      expect(await keptDraft(), isNull);
      expect(find.text(l10n.eventEditorTitlePlaceholder), findsOneWidget);
      expect(find.text(l10n.eventEditorRemaining(7)), findsOneWidget);
    });

    testWidgets('«Новая встреча» starts an empty editor', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorNewEvent));

      expect(await keptDraft(), isNull);
      expect(find.text(l10n.eventEditorTitlePlaceholder), findsOneWidget);
      expect(find.text(l10n.eventEditorDraftRestored), findsNothing);
    });
  });

  group('blocks of a filled event', () {
    testWidgets('filled blocks read like the event page and can be edited', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      expect(find.text(l10n.eventEditorVisibilityPublic), findsOneWidget);
      expect(
        find.text(
          l10n.eventEditorPeopleValue(8, l10n.eventEditorPolicyOpenShort),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Kok-Zhailau · '), findsOneWidget);
      expect(find.text(readyDraft().description), findsOneWidget);
      // A filled block has an edit control, not «Добавить».
      expect(
        find.bySemanticsLabel(
          l10n.eventEditorEditBlock(l10n.eventEditorSectionWhen),
        ),
        findsOneWidget,
      );
      // The place block shows once a place is chosen.
      expect(find.text(l10n.eventPagePlaceTitle), findsOneWidget);
    });
  });

  group('Publish (S1.4, A2)', () {
    testWidgets('with empty blocks shows every error and publishes nothing', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);

      await tapAndSettle(tester, _publish(l10n));

      expect(find.text(l10n.eventEditorErrorsMessage), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorType), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorCategory), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorWhen), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorWhere), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorCapacity), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorLength(20, 2000)), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeEventPublishRemoteDataSource.createOp,
        ),
        0,
      );
      expect(serverEvents.created, isEmpty);
    });

    testWidgets('a private event shows «Встреча опубликована» (AC1)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(visibility: DraftVisibility.private),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      await tapAndSettle(tester, _publish(l10n));

      expect(find.byType(EventEditorPublishedView), findsOneWidget);
      expect(find.text(l10n.eventEditorPublishedTitle), findsOneWidget);
      expect(find.text(l10n.eventEditorPublishedPrivate), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorOpenEvent), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorShare), findsOneWidget);
      expect(serverEvents.created, hasLength(1));
      expect(await keptDraft(), isNull);
    });

    testWidgets('the button shows the progress and ignores a second tap', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(visibility: DraftVisibility.private),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      FakeCallControl.instance.hold(FakeEventPublishRemoteDataSource.createOp);

      await tester.tap(_publish(l10n));
      await tester.pump(const Duration(milliseconds: 100));

      final button = find.byWidgetPredicate(
        (widget) => widget is KezinButton && widget.loading,
      );
      expect(button, findsOneWidget);
      expect(_button(tester, button).onPressed, isNull);

      FakeCallControl.instance.release(
        FakeEventPublishRemoteDataSource.createOp,
      );
      await settleClient(tester);
      expect(serverEvents.created, hasLength(1));
    });

    testWidgets('no network says so and holds Publish (A21)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(visibility: DraftVisibility.private),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      FakeCallControl.instance.failNextOffline(
        FakeEventPublishRemoteDataSource.createOp,
      );

      await tapAndSettle(tester, _publish(l10n));

      expect(find.text(l10n.eventEditorOfflineTitle), findsOneWidget);
      expect(_button(tester, _publish(l10n)).onPressed, isNull);
      expect(await keptDraft(), isNotNull);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditLoadRetry));
      expect(find.text(l10n.eventEditorOfflineTitle), findsNothing);
      expect(_button(tester, _publish(l10n)).onPressed, isNotNull);
    });

    testWidgets('a clear stop word shows rule P19 on the page (S5.2, AC11)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(
          visibility: DraftVisibility.private,
          description:
              'An ${FakeEventPublishRemoteDataSource.prohibitedTerm} evening '
              'for two.',
        ),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      await tapAndSettle(tester, _publish(l10n));

      expect(find.text(l10n.eventEditorProhibitedTitle), findsOneWidget);
      expect(
        buttonLabelled(l10n.eventEditorProhibitedOpenRule),
        findsOneWidget,
      );
      expect(serverEvents.created, isEmpty);
      expect(await keptDraft(), isNotNull);
    });

    testWidgets('a public event for two says it will be reviewed (S5.4)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(capacity: 2, joinPolicy: DraftJoinPolicy.approval),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));

      expect(find.text(l10n.eventEditorReviewTitle), findsOneWidget);
    });
  });

  group('editing a published event (S2)', () {
    testWidgets('all blocks are filled, the type is locked, the button is '
        '«Сохранить» (§4.7)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?eventId=e-1',
        locale: _ru,
        seed: _own,
      );
      final l10n = await l10nFor(_ru);

      expect(find.text(l10n.eventEditTitle), findsOneWidget);
      expect(find.text('Sunday hike in Kok-Zhailau'), findsOneWidget);
      expect(find.text(l10n.eventEditorTypeLocked), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorSave), findsOneWidget);
      expect(_publish(l10n), findsNothing);
      expect(find.text(l10n.eventEditorDraftOfferTitle), findsNothing);
    });

    testWidgets('another user gets the load-failed state', (tester) async {
      await pumpEditor(
        tester,
        viewer: stranger,
        query: '?eventId=e-1',
        locale: _ru,
        seed: _own,
      );
      final l10n = await l10nFor(_ru);

      expect(find.text(l10n.eventEditLoadErrorTitle), findsOneWidget);
      expect(find.byType(EventEditorView), findsNothing);
    });

    testWidgets('an unchanged event saves without a confirmation', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?eventId=e-1',
        locale: _ru,
        seed: _own,
      );
      final l10n = await l10nFor(_ru);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorSave));

      expect(find.text(l10n.eventEditNoticeTitle), findsNothing);
      expect(
        FakeCallControl.instance.calls(FakeEventEditRemoteDataSource.updateOp),
        1,
      );
      expect(find.byType(EventEditorView), findsNothing);
    });

    testWidgets('less than 2 hours to the start asks first (A8)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?eventId=e-1',
        locale: _ru,
        seed: (events) => _own(
          events,
          startAt: DateTime.now().toUtc().add(const Duration(minutes: 90)),
          joined: 3,
        ),
      );
      final l10n = await l10nFor(_ru);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorSave));
      expect(find.text(l10n.eventEditLateTitle), findsOneWidget);

      // «Отмена» of the warning, over «Отмена» of the app bar.
      await tapAndSettle(
        tester,
        buttonLabelled(l10n.eventEditorCancel).last,
      );
      expect(
        FakeCallControl.instance.calls(FakeEventEditRemoteDataSource.updateOp),
        0,
      );
      expect(find.byType(EventEditorView), findsOneWidget);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorSave));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditLateConfirm));
      expect(
        FakeCallControl.instance.calls(FakeEventEditRemoteDataSource.updateOp),
        1,
      );
    });
  });

  group('a duplicated Draft (S6, AC14)', () {
    testWidgets('everything is copied but the dates', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?duplicateOf=e-1',
        locale: _ru,
        seed: _own,
      );
      final l10n = await l10nFor(_ru);

      expect(find.text(l10n.eventEditorTitle), findsOneWidget);
      expect(find.text('Sunday hike in Kok-Zhailau'), findsOneWidget);
      expect(find.text(l10n.eventEditorDuplicatedTitle), findsOneWidget);
      expect(find.text(l10n.eventEditorWhenPlaceholder), findsOneWidget);
      expect(find.text(l10n.eventEditorRemaining(1)), findsOneWidget);
      expect(_publish(l10n), findsOneWidget);
      final kept = await keptDraft();
      expect(kept?.startAt, isNull);
      expect(kept?.title, 'Sunday hike in Kok-Zhailau');
    });
  });

  group('accessibility (NFR-06)', () {
    testWidgets('the empty editor at 200 % text on 360 dp', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        locale: _ru,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(KezinBottomActionBar), findsOneWidget);
    });
  });
}
