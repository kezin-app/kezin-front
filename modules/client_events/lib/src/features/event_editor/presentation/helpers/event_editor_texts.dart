import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String _capitalized(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

/// "10:00" of an Almaty wall-clock time.
String editorClockText(DateTime wall) =>
    '${wall.hour.toString().padLeft(2, '0')}:'
    '${wall.minute.toString().padLeft(2, '0')}';

/// «Суббота, 14 декабря 2026»: a resolved date in words (BRQ-04 R18).
String editorLongDate(BuildContext context, DateTime date) => _capitalized(
  DateFormat('EEEE, d MMMM y', _locale(context)).format(date),
);

/// «четверг 10 декабря», for «Сегодня, …».
String editorTodayDate(BuildContext context, DateTime date) =>
    DateFormat('EEEE d MMMM', _locale(context)).format(date);

/// «сб, 14 декабря 2026 · 10:00–12:00» of the Draft, in Almaty time; an end
/// on another day carries its own date.
String editorWhenText(BuildContext context, DateTime startAt, DateTime endAt) {
  final start = almatyWallTime(startAt);
  final end = almatyWallTime(endAt);
  final format = DateFormat('E, d MMMM y', _locale(context));
  final sameDay =
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
  final endText = sameDay
      ? editorClockText(end)
      : '${DateFormat('d MMMM', _locale(context)).format(end)}, '
            '${editorClockText(end)}';
  return context.l10n.eventEditorWhenValue(
    format.format(start),
    '${editorClockText(start)}–$endText',
  );
}

/// «Көк-Жайлау · ул. Горная, 1»: the place name and the address.
String editorWhereText(DraftLocation location) => [
  location.placeName,
  location.address,
].whereType<String>().where((part) => part.trim().isNotEmpty).join(' · ');

/// «До 8 человек · запись открытая».
String editorPeopleText(BuildContext context, EventDraft draft) {
  final l10n = context.l10n;
  return l10n.eventEditorPeopleValue(
    draft.capacity ?? 0,
    draft.joinPolicy == DraftJoinPolicy.open
        ? l10n.eventEditorPolicyOpenShort
        : l10n.eventEditorPolicyApprovalShort,
  );
}

/// The name of an event language as the event page writes it.
String editorLanguageName(BuildContext context, DraftLanguage language) {
  final l10n = context.l10n;
  return switch (language) {
    DraftLanguage.ru => l10n.eventPageLanguageRu,
    DraftLanguage.kk => l10n.eventPageLanguageKk,
    DraftLanguage.en => l10n.eventPageLanguageEn,
    DraftLanguage.other => l10n.eventPageLanguageOther,
  };
}

/// «Языки: русский, казахский», in the order of the options.
String editorLanguagesText(
  BuildContext context,
  Set<DraftLanguage> languages,
) => context.l10n.eventPageLanguages(
  [
    for (final language in DraftLanguage.values)
      if (languages.contains(language)) editorLanguageName(context, language),
  ].join(', '),
);

/// «Только для женщин», «От 18 до 35 лет»: what a restriction says.
String editorRestrictionText(
  BuildContext context,
  DraftRestriction restriction,
) {
  final l10n = context.l10n;
  final min = restriction.ageMin;
  final max = restriction.ageMax;
  return [
    if (restriction.gender == DraftGender.female)
      l10n.eventEditorRestrictionWomen,
    if (restriction.gender == DraftGender.male) l10n.eventEditorRestrictionMen,
    if (max != null)
      l10n.eventEditorRestrictionAgeRange(min ?? EventDraftRules.adultAge, max)
    else if (min != null)
      l10n.eventEditorRestrictionAgeFrom(min),
  ].join(', ');
}

String editorSkillName(BuildContext context, DraftSkillLevel level) {
  final l10n = context.l10n;
  return switch (level) {
    DraftSkillLevel.any => l10n.eventPageSkillAny,
    DraftSkillLevel.beginner => l10n.eventPageSkillBeginner,
    DraftSkillLevel.intermediate => l10n.eventPageSkillIntermediate,
    DraftSkillLevel.advanced => l10n.eventPageSkillAdvanced,
  };
}

/// What the «Дополнительно» row says; null when nothing is set.
String? editorExtrasText(BuildContext context, EventDraft draft) {
  final l10n = context.l10n;
  final restriction = draft.restriction;
  final skill = draft.skillLevel;
  final equipment = draft.equipment.trim();
  final amount = draft.costOutside?.amountKzt;
  final parts = [
    if (restriction != null && !restriction.isEmpty)
      l10n.eventEditorExtrasRestriction(
        editorRestrictionText(context, restriction),
      ),
    if (skill != null)
      l10n.eventPageSkillLevel(editorSkillName(context, skill)),
    if (equipment.isNotEmpty) l10n.eventEditorExtrasEquipment(equipment),
    if (draft.costOutside != null && amount != null)
      l10n.eventEditorExtrasCost(amount)
    else if (draft.costOutside != null)
      l10n.eventEditorCostCheckbox,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// The name of a block, for the accessible name of its edit control.
String editorBlockName(BuildContext context, EventEditorBlock block) {
  final l10n = context.l10n;
  return switch (block) {
    EventEditorBlock.header => l10n.eventEditorSheetHeaderTitle,
    EventEditorBlock.when => l10n.eventEditorSectionWhen,
    EventEditorBlock.where => l10n.eventEditorSectionWhere,
    EventEditorBlock.people => l10n.eventEditorSectionWho,
    EventEditorBlock.extras => l10n.eventEditorSectionExtra,
    EventEditorBlock.about => l10n.eventPageAboutTitle,
    EventEditorBlock.photos => l10n.eventEditorPhotosLabel,
  };
}

/// The text of the issue of [field] the editor shows now, or null (BRQ-04
/// A2). Which issues show is the state's rule; this only words them.
String? editorIssueText(
  BuildContext context,
  EventEditorState state,
  EventDraftField field,
) {
  final issue = state.issueOf(field);
  if (issue == null) return null;
  final l10n = context.l10n;
  return switch (issue) {
    EventDraftIssue.required => switch (field) {
      EventDraftField.visibility => l10n.eventEditorErrorTypeSheet,
      EventDraftField.title => l10n.eventEditorErrorMin(
        EventDraftRules.titleMin,
      ),
      EventDraftField.description => l10n.eventEditorErrorLength(
        EventDraftRules.descriptionMin,
        EventDraftRules.descriptionMax,
      ),
      EventDraftField.category => l10n.eventEditorErrorCategory,
      EventDraftField.startAt ||
      EventDraftField.endAt => l10n.eventEditorErrorWhen,
      EventDraftField.location => l10n.eventEditorErrorWhere,
      EventDraftField.capacity => l10n.eventEditorErrorCapacity,
      EventDraftField.languages => l10n.eventEditorErrorLanguages,
      EventDraftField.costAmount => l10n.eventEditorErrorCostAmount,
      _ => l10n.eventEditorErrorCostCovers,
    },
    EventDraftIssue.tooShort => l10n.eventEditorErrorMin(
      field == EventDraftField.title
          ? EventDraftRules.titleMin
          : EventDraftRules.descriptionMin,
    ),
    EventDraftIssue.tooLong => switch (field) {
      EventDraftField.title => l10n.eventEditorErrorLength(
        EventDraftRules.titleMin,
        EventDraftRules.titleMax,
      ),
      EventDraftField.description => l10n.eventEditorErrorLength(
        EventDraftRules.descriptionMin,
        EventDraftRules.descriptionMax,
      ),
      EventDraftField.photos => l10n.eventEditorErrorLength(
        1,
        EventDraftRules.altTextMax,
      ),
      EventDraftField.meetingPoint => l10n.eventEditorErrorLength(
        1,
        EventDraftRules.meetingNoteMax,
      ),
      EventDraftField.equipment => l10n.eventEditorErrorLength(
        1,
        EventDraftRules.equipmentMax,
      ),
      _ => l10n.eventEditorErrorLength(1, EventDraftRules.costTextMax),
    },
    EventDraftIssue.startInPast => l10n.eventEditorErrorStartInPast,
    EventDraftIssue.endNotAfterStart => l10n.eventEditorErrorEndBeforeStart,
    EventDraftIssue.capacityBelowTwo => l10n.eventEditorErrorCapacity,
    EventDraftIssue.capacityBelowJoined => l10n.eventEditorErrorCapacityJoined(
      EventDraftRules.capacityFloor(state.review.joinedCount),
    ),
    EventDraftIssue.ageBelowEighteen => l10n.eventEditorErrorAgeBelowAdult,
    EventDraftIssue.ageRangeInverted => l10n.eventEditorErrorAgeRange,
    EventDraftIssue.justificationRequired => l10n.eventEditorErrorJustification,
    EventDraftIssue.restrictionEmpty => l10n.eventEditorErrorRestrictionEmpty,
    EventDraftIssue.pointMissing => l10n.eventEditorErrorPointMissing,
  };
}
