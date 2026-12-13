import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';

final fixtureNow = DateTime.utc(2026, 12, 1, 9);

EventSummary eventSummary({
  String id = 'event-1',
  String title = 'Board games at the cafe',
  EventKind kind = EventKind.public,
  EventLifecycle state = EventLifecycle.published,
  String organizer = 'Aigerim S.',
  bool alwaysReview = false,
  bool postReviewFlagged = false,
  DateTime? reviewDueAt,
}) => EventSummary(
  eventId: id,
  title: title,
  kind: kind,
  state: state,
  categoryName: 'Games',
  organizerId: '10000000-0000-4000-8000-000000000001',
  organizerName: organizer,
  organizerDeleted: false,
  startAt: fixtureNow.add(const Duration(days: 3)),
  endAt: fixtureNow.add(const Duration(days: 3, hours: 2)),
  capacity: 12,
  goingCount: 6,
  alwaysReview: alwaysReview,
  postReviewFlagged: postReviewFlagged,
  reviewDueAt: reviewDueAt,
  removedAt: null,
  createdAt: fixtureNow.subtract(const Duration(days: 7)),
);

EventSummaryPage eventPage(
  List<EventSummary> items, {
  int page = 1,
  int pages = 1,
}) => EventSummaryPage(
  items: items,
  page: page,
  totalPages: pages,
  totalItems: items.length,
);

StaffEvent staffEvent({
  String id = 'event-1',
  EventKind kind = EventKind.public,
  EventLifecycle state = EventLifecycle.published,
  EventReviewRouting? review,
  EventCancellationInfo? cancellation,
  String? hiddenReason,
  String? returnReason,
  List<EventTransition>? transitions,
  List<EventChange> changes = const [],
  EventRecordingStatus recordingStatus = EventRecordingStatus.pending,
  String description = 'Come and join us. Bring a friend.',
}) => StaffEvent(
  eventId: id,
  title: 'Board games at the cafe',
  description: description,
  kind: kind,
  state: state,
  categoryName: 'Games',
  languages: const [EventLanguage.ru, EventLanguage.kk],
  cityName: 'Almaty',
  districtName: 'Bostandyk',
  startAt: fixtureNow.add(const Duration(days: 3)),
  endAt: fixtureNow.add(const Duration(days: 3, hours: 2)),
  address: 'Abay Avenue 150, flat 12',
  placeId: null,
  meetingPointAddress: 'By the main entrance',
  meetingPointNote: 'Look for the green sign.',
  capacity: 12,
  joinPolicy: EventJoinPolicy.open,
  restriction: null,
  photos: const [],
  organizerId: '10000000-0000-4000-8000-000000000001',
  organizerName: 'Aigerim S.',
  organizerDeleted: false,
  counts: const EventCounts(going: 6, confirmed: 6, waitlist: 1, pending: 2),
  review:
      review ??
      EventReviewRouting(
        reasons: const [EventReviewReason.pilot],
        alwaysReview: true,
        requestedAt: fixtureNow.subtract(const Duration(hours: 5)),
        targetDueAt: fixtureNow.add(const Duration(hours: 19)),
        dueAt: fixtureNow.add(const Duration(hours: 43)),
        postReviewFlagged: false,
        reviewCaseId: null,
      ),
  returnReason: returnReason,
  hiddenReason: hiddenReason,
  removedAt: null,
  cancellation: cancellation,
  recordingStatus: recordingStatus,
  firstPublishedAt: fixtureNow.subtract(const Duration(days: 2)),
  reviewRound: 1,
  unpublishedByAccountStatus: false,
  createdAt: fixtureNow.subtract(const Duration(days: 7)),
  transitions:
      transitions ??
      [
        EventTransition(
          fromState: null,
          toState: EventLifecycle.draft,
          actorKind: EventActorKind.organizer,
          actorId: 'u',
          caseId: null,
          reason: null,
          createdAt: fixtureNow.subtract(const Duration(days: 7)),
        ),
        EventTransition(
          fromState: EventLifecycle.draft,
          toState: EventLifecycle.published,
          actorKind: EventActorKind.system,
          actorId: null,
          caseId: null,
          reason: 'Passed the automatic rules.',
          createdAt: fixtureNow.subtract(const Duration(days: 6)),
        ),
      ],
  changes: changes,
);

AttendancePerson attendancePerson(
  String name, {
  String id = 'user-1',
  bool deleted = false,
}) => AttendancePerson(userId: id, displayName: name, isDeleted: deleted);

AttendanceRecord attendanceRecord({
  String id = 'record-1',
  List<AttendanceMethod> methods = const [AttendanceMethod.qr],
  String by = 'Aigerim S.',
  AttendanceActorKind kind = AttendanceActorKind.organizer,
}) => AttendanceRecord(
  recordId: id,
  methods: methods,
  createdBy: attendancePerson(by, id: 'organizer'),
  createdByKind: kind,
  createdAt: fixtureNow.subtract(const Duration(hours: 28)),
);

AttendanceParticipant attendanceParticipant(
  String name, {
  String id = 'user-1',
  AttendanceRecord? record,
  List<AttendanceCorrection> corrections = const [],
}) => AttendanceParticipant(
  person: attendancePerson(name, id: id),
  record: record,
  corrections: corrections,
);

AttendanceCorrection attendanceCorrection({
  AttendanceCorrectionAction action = AttendanceCorrectionAction.add,
  String reason = 'The Organizer confirmed by message.',
  String? caseId,
}) => AttendanceCorrection(
  correctionId: 'correction-1',
  action: action,
  method: AttendanceMethod.moderator,
  actor: attendancePerson('Dana', id: 'staff'),
  actorKind: AttendanceActorKind.moderator,
  reason: reason,
  caseId: caseId,
  createdAt: fixtureNow.subtract(const Duration(hours: 2)),
);

EventAttendance eventAttendance({
  bool editable = true,
  AttendanceReadOnlyReason? readOnlyReason,
  EventRecordingStatus status = EventRecordingStatus.notRecorded,
  List<AttendanceParticipant>? participants,
}) => EventAttendance(
  eventId: 'event-1',
  recordingStatus: status,
  windowClosesAt: fixtureNow.subtract(const Duration(hours: 6)),
  editable: editable,
  readOnlyReason: readOnlyReason,
  confirmationsCount: 2,
  participantRecordsCount: 1,
  author: attendancePerson('Aigerim S.', id: 'organizer'),
  authorRecord: AttendanceRecord(
    recordId: 'author-record',
    methods: const [AttendanceMethod.author],
    createdBy: attendancePerson('Aigerim S.', id: 'organizer'),
    createdByKind: AttendanceActorKind.system,
    createdAt: fixtureNow.subtract(const Duration(hours: 32)),
  ),
  participants:
      participants ??
      [
        attendanceParticipant(
          'Timur B.',
          id: 'u1',
          record: attendanceRecord(
            methods: const [AttendanceMethod.qr, AttendanceMethod.checkoff],
          ),
        ),
        attendanceParticipant('Ainur Z.', id: 'u2'),
      ],
);
