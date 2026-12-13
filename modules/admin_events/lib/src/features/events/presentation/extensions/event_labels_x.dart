import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:design_system/design_system.dart';

extension EventKindLabelX on EventKind {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventKind.public => l10n.eventKindPublic,
    EventKind.private => l10n.eventKindPrivate,
  };
}

extension EventLifecycleLabelX on EventLifecycle {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventLifecycle.draft => l10n.eventStateDraft,
    EventLifecycle.underReview => l10n.eventStateUnderReview,
    EventLifecycle.published => l10n.eventStatePublished,
    EventLifecycle.hidden => l10n.eventStateHidden,
    EventLifecycle.cancelled => l10n.eventStateCancelled,
    EventLifecycle.completed => l10n.eventStateCompleted,
  };

  /// The tone of the state's label; the label text always says the state.
  KezinStatusTone get tone => switch (this) {
    EventLifecycle.published => KezinStatusTone.success,
    EventLifecycle.underReview => KezinStatusTone.info,
    EventLifecycle.hidden ||
    EventLifecycle.cancelled => KezinStatusTone.warning,
    EventLifecycle.draft || EventLifecycle.completed => KezinStatusTone.neutral,
  };
}

extension EventSortKeyLabelX on EventSortKey {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventSortKey.startAt => l10n.eventsColumnStart,
    EventSortKey.createdAt => l10n.eventsColumnCreated,
    EventSortKey.reviewDueAt => l10n.eventsColumnReviewDue,
  };
}

extension EventReviewReasonLabelX on EventReviewReason {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventReviewReason.pilot => l10n.eventReviewReasonPilot,
    EventReviewReason.twoPerson => l10n.eventReviewReasonTwoPerson,
    EventReviewReason.genderRestricted =>
      l10n.eventReviewReasonGenderRestricted,
    EventReviewReason.stopWordAmbiguous =>
      l10n.eventReviewReasonStopWordAmbiguous,
    EventReviewReason.stopWordAutoHidden =>
      l10n.eventReviewReasonStopWordAutoHidden,
  };
}

extension EventJoinPolicyLabelX on EventJoinPolicy {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventJoinPolicy.open => l10n.eventJoinOpen,
    EventJoinPolicy.approval => l10n.eventJoinApproval,
  };
}

extension EventLanguageLabelX on EventLanguage {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventLanguage.ru => l10n.eventLanguageRu,
    EventLanguage.kk => l10n.eventLanguageKk,
    EventLanguage.en => l10n.eventLanguageEn,
    EventLanguage.other => l10n.eventLanguageOther,
  };
}

extension EventGenderLabelX on EventGender {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventGender.female => l10n.eventGenderFemale,
    EventGender.male => l10n.eventGenderMale,
  };
}

extension EventActorKindLabelX on EventActorKind {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventActorKind.organizer => l10n.eventActorOrganizer,
    EventActorKind.moderator => l10n.eventActorModerator,
    EventActorKind.system => l10n.eventActorSystem,
  };
}

extension EventCancelledByLabelX on EventCancelledBy {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventCancelledBy.organizer => l10n.eventActorOrganizer,
    EventCancelledBy.moderator => l10n.eventActorModerator,
    EventCancelledBy.system => l10n.eventActorSystem,
  };
}

extension EventRecordingStatusLabelX on EventRecordingStatus {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    EventRecordingStatus.pending => l10n.eventRecordingPending,
    EventRecordingStatus.recorded => l10n.eventRecordingRecorded,
    EventRecordingStatus.notRecorded => l10n.eventRecordingNotRecorded,
  };
}

extension AttendanceMethodLabelX on AttendanceMethod {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    AttendanceMethod.qr => l10n.attendanceMethodQr,
    AttendanceMethod.checkoff => l10n.attendanceMethodCheckoff,
    AttendanceMethod.moderator => l10n.attendanceMethodModerator,
    AttendanceMethod.author => l10n.attendanceMethodAuthor,
  };
}

extension AttendanceActorKindLabelX on AttendanceActorKind {
  String label(AdminEventsLocalizations l10n) => switch (this) {
    AttendanceActorKind.participant => l10n.attendanceActorParticipant,
    AttendanceActorKind.organizer => l10n.eventActorOrganizer,
    AttendanceActorKind.moderator => l10n.eventActorModerator,
    AttendanceActorKind.system => l10n.eventActorSystem,
  };
}

extension EventAgeGenderRestrictionLabelX on EventAgeGenderRestriction {
  /// Only what the Organizer set: no age part without an age limit.
  String label(AdminEventsLocalizations l10n) {
    final gender = this.gender;
    final parts = [
      ?switch ((ageMin, ageMax)) {
        (final int min, final int max) => l10n.eventRestrictionAgeRange(
          min,
          max,
        ),
        (final int min, null) => l10n.eventRestrictionAgeFrom(min),
        (null, final int max) => l10n.eventRestrictionAgeTo(max),
        (null, null) => null,
      },
      if (gender != null) l10n.eventRestrictionGender(gender.label(l10n)),
      if (justification.isNotEmpty) l10n.eventRestrictionReason(justification),
    ];
    return parts.isEmpty ? l10n.eventsEmptyValue : parts.join('; ');
  }
}

/// The server's cancellation reason codes (BRQ-04); a code this app does not
/// know yet is shown as it is.
extension EventCancelCodeLabelX on AdminEventsLocalizations {
  String cancelReasonName(String code) => switch (code) {
    'weather_or_force_majeure' => eventCancelCodeWeatherOrForceMajeure,
    'not_enough_participants' => eventCancelCodeNotEnoughParticipants,
    'organizer_cannot_attend' => eventCancelCodeOrganizerCannotAttend,
    'venue_unavailable' => eventCancelCodeVenueUnavailable,
    'other' => eventCancelCodeOther,
    'account_deleted' => eventCancelCodeAccountDeleted,
    'moderator_decision' => eventCancelCodeModeratorDecision,
    _ => code,
  };
}
