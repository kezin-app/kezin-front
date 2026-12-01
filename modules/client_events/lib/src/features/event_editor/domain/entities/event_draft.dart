import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_draft.freezed.dart';

/// The restriction of an event from the closed list (BRQ-04 R5): an age
/// range with a minimum of at least 18 and / or one gender, always with a
/// justification from the fixed list.
@freezed
abstract class DraftRestriction with _$DraftRestriction {
  const factory DraftRestriction({
    int? ageMin,
    int? ageMax,
    DraftGender? gender,
    DraftJustification? justification,
  }) = _DraftRestriction;

  const DraftRestriction._();

  /// A restriction without any criterion restricts nothing.
  bool get isEmpty => ageMin == null && ageMax == null && gender == null;
}

/// An event being prepared, kept on the device (BRQ-04 S1, R12, A18). Times
/// are UTC; the form shows them in Asia/Almaty (R2).
@freezed
abstract class EventDraft with _$EventDraft {
  const factory EventDraft({
    DraftVisibility? visibility,
    @Default('') String title,
    @Default('') String description,
    String? categoryId,
    DateTime? startAt,
    DateTime? endAt,
    int? capacity,
    @Default(DraftJoinPolicy.open) DraftJoinPolicy joinPolicy,

    /// True while the policy was switched to Approval by rule A5, so the
    /// form explains why.
    @Default(false) bool joinPolicyAdjusted,
    @Default(<DraftLanguage>{}) Set<DraftLanguage> languages,
    DraftRestriction? restriction,
    DraftSkillLevel? skillLevel,
    @Default('') String equipment,
  }) = _EventDraft;

  const EventDraft._();

  /// Nothing was entered yet; such a Draft is not kept.
  bool get isBlank =>
      visibility == null &&
      title.trim().isEmpty &&
      description.trim().isEmpty &&
      categoryId == null &&
      startAt == null &&
      endAt == null &&
      capacity == null &&
      joinPolicy == DraftJoinPolicy.open &&
      languages.isEmpty &&
      restriction == null &&
      skillLevel == null &&
      equipment.trim().isEmpty;
}
