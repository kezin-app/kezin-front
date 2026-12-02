import 'dart:math';

import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';

/// The fields of the form an issue can belong to.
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
  ageBelowEighteen,
  ageRangeInverted,
  justificationRequired,
  restrictionEmpty,

  /// A typed address without a map point (BRQ-14 AC9): needed to publish.
  pointMissing,
}

/// The rules of a Draft (BRQ-04 R2–R5, A5, AC2–AC4), pure and testable.
abstract final class EventDraftRules {
  static const titleMin = 5;
  static const titleMax = 80;
  static const descriptionMin = 20;
  static const descriptionMax = 2000;
  static const capacityMin = 2;
  static const adultAge = 18;
  static const equipmentMax = 300;
  static const meetingNoteMax = 200;
  static const photoMax = 5;
  static const photoMaxBytes = 10 * 1024 * 1024;
  static const altTextMax = 120;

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

  /// One issue per invalid field; a valid Draft returns an empty map.
  /// [now] is the instant "in the future" is measured against (R2).
  static Map<EventDraftField, EventDraftIssue> validate(
    EventDraft draft, {
    required DateTime now,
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
    final meetingNote = draft.meetingPoint?.note.trim().length ?? 0;
    if (meetingNote > meetingNoteMax) {
      issues[EventDraftField.meetingPoint] = EventDraftIssue.tooLong;
    }

    final capacity = draft.capacity;
    if (capacity == null) {
      issues[EventDraftField.capacity] = EventDraftIssue.required;
    } else if (capacity < capacityMin) {
      issues[EventDraftField.capacity] = EventDraftIssue.capacityBelowTwo;
    }

    if (draft.languages.isEmpty) {
      issues[EventDraftField.languages] = EventDraftIssue.required;
    }

    if (draft.photos.any((photo) => photo.altText.length > altTextMax)) {
      issues[EventDraftField.photos] = EventDraftIssue.tooLong;
    } else if (draft.photos.any((photo) => photo.altText.trim().isEmpty)) {
      // Publish is blocked with an error on that photo (A17, AC15).
      issues[EventDraftField.photos] = EventDraftIssue.required;
    }

    if (draft.equipment.trim().length > equipmentMax) {
      issues[EventDraftField.equipment] = EventDraftIssue.tooLong;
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
