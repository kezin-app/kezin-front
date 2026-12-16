import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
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

/// Where the event takes place (BRQ-04 R6, S7): a catalog place or an
/// address. An address typed while the map provider was down has no point
/// (BRQ-14 AC9); the point is needed before it can be published.
@freezed
abstract class DraftLocation with _$DraftLocation {
  const factory DraftLocation({
    required String address,
    String? placeId,
    String? placeName,
    double? latitude,
    double? longitude,
  }) = _DraftLocation;

  const DraftLocation._();

  bool get hasPoint => latitude != null && longitude != null;
}

/// The optional meeting point, a separate field from the location (R6).
@freezed
abstract class DraftMeetingPoint with _$DraftMeetingPoint {
  const factory DraftMeetingPoint({
    required String address,
    double? latitude,
    double? longitude,
    @Default('') String note,
  }) = _DraftMeetingPoint;
}

/// What the participants pay outside the app (BRQ-04 A4): once stated, the
/// amount and what it covers are mandatory. The app handles no payments.
@freezed
abstract class DraftCostOutside with _$DraftCostOutside {
  const factory DraftCostOutside({
    /// Tenge per person.
    int? amountKzt,
    @Default('') String covers,

    /// How it is paid, as the Organizer chose or wrote it; empty is unset.
    @Default('') String howPaid,
  }) = _DraftCostOutside;
}

/// An event being prepared, kept on the device (BRQ-04 S1, R12, A18). Times
/// are UTC; the editor shows them in Asia/Almaty (R2).
@freezed
abstract class EventDraft with _$EventDraft {
  const factory EventDraft({
    /// Idempotency key of the publication, assigned with the first save.
    String? clientDraftId,
    DraftVisibility? visibility,
    @Default('') String title,
    @Default('') String description,
    String? categoryId,
    DateTime? startAt,
    DateTime? endAt,
    DraftLocation? location,
    DraftMeetingPoint? meetingPoint,
    int? capacity,
    @Default(DraftJoinPolicy.open) DraftJoinPolicy joinPolicy,

    /// True while the policy was switched to Approval by rule A5, so the
    /// editor explains why.
    @Default(false) bool joinPolicyAdjusted,
    @Default(<DraftLanguage>{}) Set<DraftLanguage> languages,
    DraftRestriction? restriction,
    DraftSkillLevel? skillLevel,
    @Default('') String equipment,
    DraftCostOutside? costOutside,

    /// Up to 5 photos; the first is the cover (BRQ-04 R7).
    @Default(<DraftPhoto>[]) List<DraftPhoto> photos,

    /// One optional description for all [photos], sent as the alt text of
    /// each of them; empty means none (founder decision 2026-12-05, replaces
    /// the per-photo description of BRQ-04 A17).
    @Default('') String photosAltText,

    /// When the Draft was last kept on the device; null for a Draft kept
    /// before this was recorded and for an event being edited.
    DateTime? savedAt,
  }) = _EventDraft;

  const EventDraft._();

  /// Nothing was entered yet; such a Draft is not kept. The languages do
  /// not count: they are prefilled from the app language (R17).
  bool get isBlank =>
      visibility == null &&
      title.trim().isEmpty &&
      description.trim().isEmpty &&
      categoryId == null &&
      startAt == null &&
      endAt == null &&
      location == null &&
      meetingPoint == null &&
      capacity == null &&
      joinPolicy == DraftJoinPolicy.open &&
      restriction == null &&
      skillLevel == null &&
      equipment.trim().isEmpty &&
      costOutside == null &&
      photos.isEmpty &&
      photosAltText.trim().isEmpty;

  /// The alt text every photo is sent with: the shared description, trimmed.
  String get photoAltText => photosAltText.trim();
}
