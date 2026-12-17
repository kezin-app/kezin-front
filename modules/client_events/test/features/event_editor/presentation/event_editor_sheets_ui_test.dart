// The bottom sheets of the event editor (BRQ-04 S1, R3-R7, R17-R20, A2-A5,
// A9, A17, A26): one per block, each with its validation, on the real
// screen over fakes.
import 'package:client_events/client_events.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_about_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_extras_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_header_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_people_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_photos_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_when_sheet.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'event_editor_test_support.dart';

const _ru = Locale('ru');

Future<void> _open(
  WidgetTester tester,
  ClientEventsLocalizations l10n,
  String block, {
  bool filled = false,
}) => tapAndSettle(
  tester,
  find
      .bySemanticsLabel(
        filled
            ? l10n.eventEditorEditBlock(block)
            : l10n.eventEditorAddBlock(block),
      )
      .first,
);

Future<void> _done(WidgetTester tester, ClientEventsLocalizations l10n) =>
    tapAndSettle(tester, buttonLabelled(l10n.eventEditorDone));

/// The editable text of the [index]-th date (or time) field of «Когда».
Finder _date(int index) => find.descendant(
  of: find.byType(KezinDateField).at(index),
  matching: find.byType(EditableText),
);

Finder _time(int index) => find.descendant(
  of: find.byType(KezinTimeField).at(index),
  matching: find.byType(EditableText),
);

String _text(WidgetTester tester, Finder field) =>
    tester.widget<EditableText>(field).controller.text;

bool _focused(WidgetTester tester, Finder field) =>
    tester.widget<EditableText>(field).focusNode.hasFocus;

String _two(int value) => value.toString().padLeft(2, '0');

/// A day [days] ahead on the Almaty wall clock.
DateTime _ahead(int days) =>
    almatyWallTime(DateTime.now().toUtc()).add(Duration(days: days));

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(field, text);
  await settleClient(tester);
}

FakeOrganizerEvent _own(FakeOrganizerEvents events, {int joined = 0}) {
  final start = DateTime.now().toUtc().add(const Duration(days: 5));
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

void main() {
  group('«Название и тип» (R3, R21)', () {
    testWidgets('«Готово» with errors keeps the sheet and shows them (A2, '
        'AC29)', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSheetHeaderTitle);
      expect(find.byType(EventEditorHeaderSheet), findsOneWidget);
      // Nothing shows before the Organizer asked.
      expect(find.text(l10n.eventEditorErrorTypeSheet), findsNothing);

      await typeInto(tester, l10n.eventEditorTitleLabel, 'Пох');
      await _done(tester, l10n);

      expect(find.byType(EventEditorHeaderSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorTypeSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorMin(5)), findsWidgets);
      expect(find.text(l10n.eventEditorErrorCategory), findsWidgets);
    });

    testWidgets('the type, title and category fill the header', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSheetHeaderTitle);

      await tapAndSettle(
        tester,
        find.widgetWithText(
          KezinChoiceChip,
          l10n.eventEditorVisibilityPrivate,
        ),
      );
      await typeInto(tester, l10n.eventEditorTitleLabel, 'На Көк-Жайлау');
      await tapAndSettle(tester, find.byType(KezinChoiceChip).at(2));
      await _done(tester, l10n);

      expect(find.byType(EventEditorHeaderSheet), findsNothing);
      expect(find.text('На Көк-Жайлау'), findsOneWidget);
      expect(find.text(l10n.eventEditorVisibilityPrivate), findsOneWidget);
      // Type, title and category are filled: 4 left (R20).
      expect(find.text(l10n.eventEditorRemaining(4)), findsOneWidget);
      final draft = await keptDraft();
      expect(draft?.visibility, DraftVisibility.private);
      expect(draft?.categoryId, isNotNull);
    });

    testWidgets('the type of a published event is locked (§4.7)', (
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
      await _open(
        tester,
        l10n,
        l10n.eventEditorSheetHeaderTitle,
        filled: true,
      );

      expect(find.text(l10n.eventEditorTypeLockedSheet), findsOneWidget);
      final chip = tester.widget<KezinChoiceChip>(
        find.widgetWithText(KezinChoiceChip, l10n.eventEditorVisibilityPublic),
      );
      expect(chip.enabled, isFalse);
      expect(chip.selected, isTrue);
    });
  });

  group('«Когда» (R2, R18, R19)', () {
    testWidgets('opens ready to type; the focus moves on and the end is '
        'prefilled two hours later (AC24, AC25)', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWhen);

      expect(find.byType(EventEditorWhenSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorDateExample), findsOneWidget);
      expect(find.text(l10n.eventEditorEndAfterStart), findsOneWidget);
      expect(_focused(tester, _date(0)), isTrue);
      expect(
        tester.widget<EditableText>(_date(0)).keyboardType,
        TextInputType.number,
      );

      final day = _ahead(5);
      await _type(tester, _date(0), '${_two(day.day)}.${_two(day.month)}');
      expect(_focused(tester, _time(0)), isTrue);

      await _type(tester, _time(0), '10:00');
      expect(_focused(tester, _date(1)), isTrue);
      expect(_text(tester, _date(1)), '${_two(day.day)}.${_two(day.month)}');
      expect(_text(tester, _time(1)), '12:00');
      expect(find.text(l10n.eventEditorSameDay), findsOneWidget);

      await _done(tester, l10n);
      expect(find.byType(EventEditorWhenSheet), findsNothing);
      expect(find.textContaining('10:00–12:00'), findsOneWidget);
      final draft = await keptDraft();
      final start = almatyWallTime(draft?.startAt ?? DateTime(0));
      expect([start.month, start.day, start.hour], [day.month, day.day, 10]);
      expect(
        draft?.endAt,
        draft?.startAt?.add(const Duration(hours: 2)),
      );
    });

    testWidgets('a time of today that has passed is an error under the '
        'time (R2)', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWhen);
      final today = _ahead(0);

      await _type(tester, _date(0), '${_two(today.day)}.${_two(today.month)}');
      await _type(tester, _time(0), '00:00');

      expect(find.text(l10n.eventEditorErrorStartInPast), findsWidgets);
      expect(find.textContaining('Сегодня, '), findsOneWidget);
      await _done(tester, l10n);
      expect(find.byType(EventEditorWhenSheet), findsOneWidget);
    });

    testWidgets('an end before the start is an error under the end time '
        '(AC2)', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWhen);
      final day = _ahead(5);

      await _type(tester, _date(0), '${_two(day.day)}.${_two(day.month)}');
      await _type(tester, _time(0), '10:00');
      await _type(tester, _time(1), '09:00');

      expect(find.text(l10n.eventEditorErrorEndBeforeStart), findsWidgets);
      await _done(tester, l10n);
      expect(find.byType(EventEditorWhenSheet), findsOneWidget);
    });

    testWidgets('«Готово» without a date says what is missing', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWhen);

      await _done(tester, l10n);

      expect(find.byType(EventEditorWhenSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorWhen), findsWidgets);
    });

    testWidgets('the calendar icon opens the date picker above the sheet', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWhen);

      await tester.tap(find.bySemanticsLabel('Открыть календарь').first);
      await settleClient(tester);

      expect(find.byType(KezinDatePicker), findsOneWidget);
      expect(find.text(l10n.eventEditorDatePickerTitle), findsOneWidget);
      expect(
        buttonLabelled(l10n.eventEditorDatePickerConfirm),
        findsOneWidget,
      );
    });

    testWidgets('a filled event opens on its values', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await _open(tester, l10n, l10n.eventEditorSectionWhen, filled: true);

      final start = almatyWallTime(readyDraft().startAt ?? DateTime(0));
      expect(
        _text(tester, _date(0)),
        '${_two(start.day)}.${_two(start.month)}',
      );
      expect(_text(tester, _time(0)), '13:00');
      expect(_text(tester, _time(1)), '16:00');
      expect(_focused(tester, _date(0)), isFalse);
    });
  });

  group('«Кто может присоединиться» (R4, R17)', () {
    testWidgets('opens with a capacity and the app language (AC23)', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWho);

      expect(find.byType(EventEditorPeopleSheet), findsOneWidget);
      expect(
        tester.widget<KezinNumberField>(find.byType(KezinNumberField)).value,
        8,
      );
      expect(find.text(l10n.eventEditorLanguagesHelper), findsOneWidget);
      final chip = tester.widget<KezinFilterChip>(
        find.widgetWithText(KezinFilterChip, l10n.eventEditorLanguageRu),
      );
      expect(chip.selected, isTrue);
      expect((await keptDraft())?.capacity, 8);
    });

    testWidgets('no language is an error once «Готово» was tapped', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWho);

      await tapAndSettle(
        tester,
        find.widgetWithText(KezinFilterChip, l10n.eventEditorLanguageRu),
      );
      await _done(tester, l10n);

      expect(find.byType(EventEditorPeopleSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorLanguages), findsWidgets);
    });

    testWidgets('a public event for two is by request, with the reason '
        '(A5, AC3)', (tester) async {
      await pumpEditor(
        tester,
        viewer: member,
        draft: readyDraft(capacity: 3),
        locale: _ru,
      );
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      await _open(tester, l10n, l10n.eventEditorSectionWho, filled: true);
      expect(find.text(l10n.eventEditorJoinAdjustedTitle), findsNothing);

      tester
          .widget<KezinNumberField>(find.byType(KezinNumberField))
          .onChanged
          ?.call(2);
      await settleClient(tester);

      expect(find.text(l10n.eventEditorJoinAdjustedTitle), findsOneWidget);
      expect(find.text(l10n.eventEditorJoinOpenUnavailable), findsOneWidget);
      final draft = await keptDraft();
      expect(draft?.joinPolicy, DraftJoinPolicy.approval);
      expect(draft?.capacity, 2);
    });

    testWidgets('an edit cannot go below the people who joined (A9, AC6)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?eventId=e-1',
        locale: _ru,
        seed: (events) => _own(events, joined: 4),
      );
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionWho, filled: true);

      tester
          .widget<KezinNumberField>(find.byType(KezinNumberField))
          .onChanged
          ?.call(3);
      await settleClient(tester);

      expect(find.text(l10n.eventEditCapacityTitle), findsOneWidget);
      expect(find.text(l10n.eventEditCapacityMessage(5)), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorCapacityJoined(5)), findsWidgets);

      // Four joined and the Organizer: four places are one too few (D-4).
      tester
          .widget<KezinNumberField>(find.byType(KezinNumberField))
          .onChanged
          ?.call(4);
      await settleClient(tester);
      expect(find.text(l10n.eventEditCapacityTitle), findsOneWidget);

      tester
          .widget<KezinNumberField>(find.byType(KezinNumberField))
          .onChanged
          ?.call(5);
      await settleClient(tester);
      expect(find.text(l10n.eventEditCapacityTitle), findsNothing);
    });
  });

  group('«О встрече» (R3)', () {
    testWidgets('a short description is an error at once', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, find.text(l10n.eventEditorAboutPlaceholder));
      expect(find.byType(EventEditorAboutSheet), findsOneWidget);

      await typeInto(tester, l10n.eventEditorDescriptionLabel, 'Идём в горы');

      expect(find.text(l10n.eventEditorErrorMin(20)), findsWidgets);
      await _done(tester, l10n);
      expect(find.byType(EventEditorAboutSheet), findsOneWidget);

      await typeInto(
        tester,
        l10n.eventEditorDescriptionLabel,
        'Идём в спокойном темпе и знакомимся.',
      );
      await _done(tester, l10n);
      expect(find.byType(EventEditorAboutSheet), findsNothing);
      expect(find.text('Идём в спокойном темпе и знакомимся.'), findsOneWidget);
    });
  });

  group('«Фото» (R7, A17, A26)', () {
    Future<ClientEventsLocalizations> openPhotos(WidgetTester tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosChoose));
      expect(find.byType(EventEditorPhotosSheet), findsOneWidget);
      return l10n;
    }

    testWidgets('the first use of the gallery explains the access, then the '
        'photo uploads', (tester) async {
      final l10n = await openPhotos(tester);
      final picker = sl<FakeEventPhotoPicker>()
        ..next = [FakeEventPhotoPicker.jpeg('walk.jpg', kilobytes: 2048)];

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      expect(find.text(l10n.eventEditorPhotoMenuTitle), findsOneWidget);
      expect(find.text(l10n.eventEditorPhotoDelete), findsNothing);
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoGallery));

      expect(find.byType(KezinPermissionDialog), findsOneWidget);
      expect(find.text(l10n.eventEditorPhotosAccessTitle), findsOneWidget);
      expect(picker.lastSource, isNull);

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorAllow));

      expect(picker.lastSource, PhotoSource.gallery);
      expect(picker.lastLimit, 5);
      expect(find.text('walk.jpg'), findsNothing);
      expect(find.text(l10n.eventEditorPhotoName(1)), findsOneWidget);
      expect(find.text(l10n.eventEditorPhotoSize('2,0')), findsOneWidget);
      expect((await keptDraft())?.photos, hasLength(1));

      // The second time the device is asked directly.
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoGallery));
      expect(find.byType(KezinPermissionDialog), findsNothing);
    });

    testWidgets('«Не сейчас» changes nothing', (tester) async {
      final l10n = await openPhotos(tester);
      final picker = sl<FakeEventPhotoPicker>();

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoTake));
      expect(find.text(l10n.eventEditorCameraAccessTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorNotNow));

      expect(picker.lastSource, isNull);
      expect(find.byType(EventEditorPhotosSheet), findsOneWidget);
    });

    testWidgets('a refused access offers the device settings', (tester) async {
      final l10n = await openPhotos(tester);
      sl<FakeEventPhotoPicker>().denied = true;

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoTake));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorAllow));

      expect(find.text(l10n.eventEditorCameraDenied), findsOneWidget);
      expect(buttonLabelled(l10n.eventEditorOpenSettings), findsOneWidget);
    });

    testWidgets('a photo over 10 MB stays with its reason and the others '
        'are kept', (tester) async {
      final l10n = await openPhotos(tester);
      sl<FakeEventPhotoPicker>().next = [
        FakeEventPhotoPicker.jpeg('ok.jpg'),
        FakeEventPhotoPicker.jpeg('big.jpg', kilobytes: 11 * 1024),
      ];

      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoGallery));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorAllow));

      // Thumbnails, never the file names of the picker.
      expect(find.text('ok.jpg'), findsNothing);
      expect(find.text('big.jpg'), findsNothing);
      expect(find.text(l10n.eventEditorPhotoName(1)), findsOneWidget);
      expect(find.text(l10n.eventEditorPhotoName(2)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(KezinAttachmentCard),
          matching: find.byType(Image),
        ),
        findsNWidgets(2),
      );
      expect(find.text(l10n.eventEditorPhotoTooLarge), findsOneWidget);
      // Trying the same file again cannot help.
      expect(find.text(l10n.eventEditLoadRetry), findsNothing);
      expect((await keptDraft())?.photos, hasLength(1));
    });

    testWidgets('a photo is removed from its row and the description is '
        'optional (A17)', (tester) async {
      final l10n = await openPhotos(tester);
      sl<FakeEventPhotoPicker>().next = [FakeEventPhotoPicker.jpeg('a.jpg')];
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotosAdd));
      await tapAndSettle(tester, find.text(l10n.eventEditorPhotoGallery));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorAllow));
      await typeInto(tester, l10n.eventEditorPhotosAltLabel, 'Группа у ручья');
      expect((await keptDraft())?.photosAltText, 'Группа у ручья');

      await tapAndSettle(
        tester,
        find.bySemanticsLabel(l10n.eventEditorPhotoRemove),
      );

      expect(find.text('a.jpg'), findsNothing);
      expect((await keptDraft())?.photos, isEmpty);
      await _done(tester, l10n);
      expect(find.byType(EventEditorPhotosSheet), findsNothing);
    });
  });

  group('«Дополнительно» (R5, A4, A9)', () {
    testWidgets('a restriction needs who can join and a justification', (
      tester,
    ) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionExtra);
      expect(find.byType(EventEditorExtrasSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorRestrictionWho), findsNothing);

      await tapAndSettle(
        tester,
        find.text(l10n.eventEditorRestrictionCheckbox),
      );

      expect(find.text(l10n.eventEditorRestrictionWho), findsOneWidget);
      expect(find.text(l10n.eventEditorJustificationLabel), findsOneWidget);
      // Nothing is wrong yet: the Organizer has only ticked the box.
      expect(find.text(l10n.eventEditorErrorJustification), findsNothing);
      // Publish is blocked without a justification (R5, AC4).
      await _done(tester, l10n);
      expect(find.byType(EventEditorExtrasSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorJustification), findsOneWidget);

      // Unchecking drops the restriction and the sheet can close.
      await tapAndSettle(
        tester,
        find.text(l10n.eventEditorRestrictionCheckbox),
      );
      expect((await keptDraft())?.restriction, isNull);
      await _done(tester, l10n);
      expect(find.byType(EventEditorExtrasSheet), findsNothing);
    });

    testWidgets('cost outside the app is a checkbox that asks for the amount '
        'and what it covers (A4)', (tester) async {
      await pumpEditor(tester, viewer: member, locale: _ru);
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionExtra);
      expect(find.text(l10n.eventEditorCostAmountLabel), findsNothing);

      await tapAndSettle(tester, find.text(l10n.eventEditorCostCheckbox));
      expect(find.text(l10n.eventEditorCostNotice), findsOneWidget);
      await _done(tester, l10n);
      expect(find.byType(EventEditorExtrasSheet), findsOneWidget);
      expect(find.text(l10n.eventEditorErrorCostAmount), findsWidgets);
      expect(find.text(l10n.eventEditorErrorCostCovers), findsWidgets);

      await typeInto(tester, l10n.eventEditorCostAmountLabel, '3000');
      await typeInto(tester, l10n.eventEditorCostCoversLabel, 'Вход в парк');
      await _done(tester, l10n);

      expect(find.byType(EventEditorExtrasSheet), findsNothing);
      expect(find.text(l10n.eventEditorExtrasCost(3000)), findsOneWidget);
      final cost = (await keptDraft())?.costOutside;
      expect(
        cost,
        const DraftCostOutside(amountKzt: 3000, covers: 'Вход в парк'),
      );
    });

    testWidgets('a restriction cannot be added once people joined (A9)', (
      tester,
    ) async {
      await pumpEditor(
        tester,
        viewer: member,
        query: '?eventId=e-1',
        locale: _ru,
        seed: (events) => _own(events, joined: 2),
      );
      final l10n = await l10nFor(_ru);
      await _open(tester, l10n, l10n.eventEditorSectionExtra);

      expect(find.text(l10n.eventEditRestrictionLockedHelper), findsOneWidget);
      expect(find.text(l10n.eventEditorRestrictionCheckbox), findsNothing);
    });
  });
}
