import 'dart:math';

import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_review.dart';

/// The fields of the editor an issue can belong to.
enum EventDraftField {
  visibility,
  title,
  description,
  category,
  startAt,
  endAt,
  location,
  meetingPoint,
  capacity,
  languages,
  photos,
  ageMin,
  ageMax,
  restriction,
  justification,
  equipment,
  costAmount,
  costCovers,
  costHowPaid,
}

/// What is wrong with a field. [required] means "not filled in yet": it is
/// shown only after the Organizer asked for validation, every other issue
/// at once (BRQ-04 A2).
enum EventDraftIssue {
  required,
  tooShort,
  tooLong,
  startInPast,
  endNotAfterStart,
  capacityBelowTwo,

  /// An edit sets the capacity below the people who joined (A9, AC6).
  capacityBelowJoined,
  ageBelowEighteen,
  ageRangeInverted,
  justificationRequired,
  restrictionEmpty,

  /// A typed address without a map point (BRQ-14 AC9): needed to publish.
  pointMissing,
}

/// The rules of a Draft (BRQ-04 R2–R5, R17, R20, R21, A3, A5, A8, A9,
/// AC2–AC4), pure and testable.
abstract final class EventDraftRules {
  static const titleMin = 5;
  static const titleMax = 80;
  static const descriptionMin = 20;
  static const descriptionMax = 2000;
  static const capacityMin = 2;

  /// The smallest capacity of an event [joinedCount] participants joined
  /// (A9): the capacity includes the Organizer (R4, decision D-4), so this
  /// is also the number of people going the event page shows.
  static int capacityFloor(int joinedCount) => joinedCount + 1;

  /// The capacity the «Кто может присоединиться» sheet opens with for an
  /// event that has none yet (the default of Figma `Editor/Sheet/People`).
  static const capacityStart = 8;
  static const adultAge = 18;
  static const equipmentMax = 300;
  static const meetingNoteMax = 200;
  static const photoMax = 5;
  static const photoMaxBytes = 10 * 1024 * 1024;
  static const altTextMax = 120;
  static const costTextMax = 200;

  /// The start is "soon" within this time: no 24 h reminder (A3).
  static const soon = Duration(hours: 1);

  /// An edit this close to the start may count as a cancellation (A8).
  static const lateEdit = Duration(hours: 2);

  /// The event languages of a new event: the app UI language when it is one
  /// of the event languages (R17, AC23).
  static Set<DraftLanguage> defaultLanguages(String languageCode) {
    final language = DraftLanguage.fromWire(languageCode);
    return language == null || language == DraftLanguage.other
        ? const {}
        : {language};
  }

  /// A new event: nothing chosen but the languages (R17, R21) and, for
  /// "Create an event here", the place.
  static EventDraft fresh({
    required String languageCode,
    DraftLocation? location,
  }) => EventDraft(
    languages: defaultLanguages(languageCode),
    location: location,
  );

  /// Rule A5: a Public Event for two people uses Approval. The flag
  /// [EventDraft.joinPolicyAdjusted] tells the form to explain the switch
  /// and falls again once the condition no longer holds.
  static EventDraft normalize(EventDraft draft) {
    final needsApproval =
        draft.visibility == DraftVisibility.public &&
        draft.capacity == capacityMin;
    if (needsApproval && draft.joinPolicy == DraftJoinPolicy.open) {
      return draft.copyWith(
        joinPolicy: DraftJoinPolicy.approval,
        joinPolicyAdjusted: true,
      );
    }
    if (!needsApproval && draft.joinPolicyAdjusted) {
      return draft.copyWith(joinPolicyAdjusted: false);
    }
    return draft;
  }

  /// Whether an edit changes the date, time, Event Location or Meeting Point:
  /// then participants are notified, confirmations reset and leaving is
  /// penalty-free for 24 h (BRQ-04 S2.2, R8, AC5).
  static bool changesScheduleOrPlace(EventDraft before, EventDraft after) {
    final a = before.location;
    final b = after.location;
    final locationChanged =
        a?.placeId != b?.placeId ||
        (a?.placeId == null &&
            (a?.address != b?.address ||
                a?.latitude != b?.latitude ||
                a?.longitude != b?.longitude));
    final c = before.meetingPoint;
    final d = after.meetingPoint;
    final meetingChanged =
        (c == null) != (d == null) ||
        (c != null &&
            d != null &&
            (c.address != d.address ||
                c.latitude != d.latitude ||
                c.longitude != d.longitude));
    return before.startAt != after.startAt ||
        before.endAt != after.endAt ||
        locationChanged ||
        meetingChanged;
  }

  /// The required values still empty (R20, AC26, AC27): type, title,
  /// category, description, date and time, place, capacity and languages.
  /// Photos and the extras never count.
  static int emptyRequired(EventDraft draft) => [
    draft.visibility == null,
    draft.title.trim().isEmpty,
    draft.categoryId == null,
    draft.description.trim().isEmpty,
    draft.startAt == null || draft.endAt == null,
    draft.location == null,
    draft.capacity == null,
    draft.languages.isEmpty,
  ].where((empty) => empty).length;

  /// A Public Event for two people and an event with a gender restriction
  /// are always reviewed before publication (S5.4, AC10).
  static bool needsModeratorReview(EventDraft draft) =>
      (draft.visibility == DraftVisibility.public &&
          draft.capacity == capacityMin) ||
      draft.restriction?.gender != null;

  /// Everything the rules say about [draft] at [now]. [joinedCount] and
  /// [original] are those of the event being edited (A9); a new event has
  /// neither.
  static EventDraftReview review(
    EventDraft draft, {
    required DateTime now,
    int joinedCount = 0,
    EventDraft? original,
  }) {
    final start = draft.startAt;
    return EventDraftReview(
      issues: validate(draft, now: now, joinedCount: joinedCount),
      emptyRequired: emptyRequired(draft),
      needsModeratorReview: needsModeratorReview(draft),
      startsWithinHour:
          start != null && start.isAfter(now) && start.difference(now) < soon,
      restrictionLocked:
          original != null && original.restriction == null && joinedCount > 0,
      joinedCount: joinedCount,
    );
  }

  /// Whether an edit [lateEdit] or less before the start of an event people
  /// joined is being saved (A8). The start is the one participants know.
  static bool isLateEdit(
    EventDraft original, {
    required DateTime now,
    required int joinedCount,
  }) {
    final start = original.startAt;
    return joinedCount > 0 &&
        start != null &&
        start.isAfter(now) &&
        start.difference(now) < lateEdit;
  }

  /// One issue per invalid field; a valid Draft returns an empty map.
  /// [now] is the instant "in the future" is measured against (R2);
  /// [joinedCount] is the floor of the capacity of an edited event (A9).
  static Map<EventDraftField, EventDraftIssue> validate(
    EventDraft draft, {
    required DateTime now,
    int joinedCount = 0,
  }) {
    final issues = <EventDraftField, EventDraftIssue>{};
    if (draft.visibility == null) {
      issues[EventDraftField.visibility] = EventDraftIssue.required;
    }

    final title = draft.title.trim();
    if (title.isEmpty) {
      issues[EventDraftField.title] = EventDraftIssue.required;
    } else if (title.length < titleMin) {
      issues[EventDraftField.title] = EventDraftIssue.tooShort;
    } else if (title.length > titleMax) {
      issues[EventDraftField.title] = EventDraftIssue.tooLong;
    }

    final description = draft.description.trim();
    if (description.isEmpty) {
      issues[EventDraftField.description] = EventDraftIssue.required;
    } else if (description.length < descriptionMin) {
      issues[EventDraftField.description] = EventDraftIssue.tooShort;
    } else if (description.length > descriptionMax) {
      issues[EventDraftField.description] = EventDraftIssue.tooLong;
    }

    if (draft.categoryId == null) {
      issues[EventDraftField.category] = EventDraftIssue.required;
    }

    final start = draft.startAt;
    final end = draft.endAt;
    if (start == null) {
      issues[EventDraftField.startAt] = EventDraftIssue.required;
    } else if (!start.isAfter(now)) {
      issues[EventDraftField.startAt] = EventDraftIssue.startInPast;
    }
    if (end == null) {
      issues[EventDraftField.endAt] = EventDraftIssue.required;
    } else if (start != null && !end.isAfter(start)) {
      issues[EventDraftField.endAt] = EventDraftIssue.endNotAfterStart;
    }

    final location = draft.location;
    if (location == null || location.address.trim().isEmpty) {
      issues[EventDraftField.location] = EventDraftIssue.required;
    } else if (!location.hasPoint && location.placeId == null) {
      issues[EventDraftField.location] = EventDraftIssue.pointMissing;
    }
    final meetingText = draft.meetingPoint?.address.trim().length ?? 0;
    if (meetingText > meetingNoteMax) {
      issues[EventDraftField.meetingPoint] = EventDraftIssue.tooLong;
    }

    final capacity = draft.capacity;
    if (capacity == null) {
      issues[EventDraftField.capacity] = EventDraftIssue.required;
    } else if (capacity < capacityMin) {
      issues[EventDraftField.capacity] = EventDraftIssue.capacityBelowTwo;
    } else if (capacity < capacityFloor(joinedCount)) {
      issues[EventDraftField.capacity] = EventDraftIssue.capacityBelowJoined;
    }

    if (draft.languages.isEmpty) {
      issues[EventDraftField.languages] = EventDraftIssue.required;
    }

    // The shared description of the photos is optional (founder decision
    // 2026-12-05); only its length is checked.
    if (draft.photos.isNotEmpty && draft.photoAltText.length > altTextMax) {
      issues[EventDraftField.photos] = EventDraftIssue.tooLong;
    }

    if (draft.equipment.trim().length > equipmentMax) {
      issues[EventDraftField.equipment] = EventDraftIssue.tooLong;
    }

    final cost = draft.costOutside;
    if (cost != null) {
      if (cost.amountKzt == null) {
        issues[EventDraftField.costAmount] = EventDraftIssue.required;
      }
      final covers = cost.covers.trim();
      if (covers.isEmpty) {
        issues[EventDraftField.costCovers] = EventDraftIssue.required;
      } else if (covers.length > costTextMax) {
        issues[EventDraftField.costCovers] = EventDraftIssue.tooLong;
      }
      if (cost.howPaid.trim().length > costTextMax) {
        issues[EventDraftField.costHowPaid] = EventDraftIssue.tooLong;
      }
    }

    final restriction = draft.restriction;
    if (restriction != null) {
      final min = restriction.ageMin;
      final max = restriction.ageMax;
      if (restriction.isEmpty) {
        issues[EventDraftField.restriction] = EventDraftIssue.restrictionEmpty;
      }
      if (min != null && min < adultAge) {
        issues[EventDraftField.ageMin] = EventDraftIssue.ageBelowEighteen;
      }
      if (max != null && max < adultAge) {
        issues[EventDraftField.ageMax] = EventDraftIssue.ageBelowEighteen;
      } else if (min != null && max != null && max < min) {
        issues[EventDraftField.ageMax] = EventDraftIssue.ageRangeInverted;
      }
      if (restriction.justification == null) {
        issues[EventDraftField.justification] =
            EventDraftIssue.justificationRequired;
      }
    }
    return issues;
  }
}

/// A new random version-4 id for [EventDraft.clientDraftId].
String newClientDraftId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int from, int to) => bytes
      .sublist(from, to)
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}
