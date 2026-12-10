import 'package:admin_api/admin_api.dart';

/// The events the fake server of the Web Admin plays with, relative to the
/// clock so the review deadlines and the 24-hour correction window always
/// fall where the story needs them. Names are invented. One place holds
/// them for the event lookup, the staff card and the attendance tab.
abstract final class FakeEventSeed {
  static String id(int number) =>
      '00000000-0000-4000-8000-${number.toString().padLeft(12, '0')}';

  /// Organizers.
  static const aigerim = (
    id: '10000000-0000-4000-8000-000000000001',
    name: 'Aigerim S.',
  );
  static const marat = (
    id: '10000000-0000-4000-8000-000000000002',
    name: 'Marat K.',
  );
  static const dana = (
    id: '10000000-0000-4000-8000-000000000003',
    name: 'Dana T.',
  );

  /// A published Public Event in three days.
  static String get upcoming => id(1);

  /// Published, flagged for review after publication.
  static String get flagged => id(2);

  /// A published Private Event: staff see its address.
  static String get privateEvent => id(3);

  /// In review (always review, pilot and two-person reasons).
  static String get inReview => id(4);

  /// Hidden by the stop-word list.
  static String get hidden => id(5);

  /// Cancelled by its Organizer: no Attendance tab.
  static String get cancelled => id(6);

  /// Ended 30 hours ago and not recorded: the window is closed.
  static String get notRecorded => id(7);

  /// Ended three hours ago: inside the 24-hour window.
  static String get insideWindow => id(8);

  /// Ended five days ago and recorded.
  static String get recorded => id(9);

  /// Ended 30 hours ago, recorded with one participant record.
  static String get oneRecord => id(10);

  /// A draft.
  static String get draft => id(11);

  /// In review with a gender restriction.
  static String get genderRestricted => id(12);

  /// A dispute case id the fake refuses as `ADMIN_CASE_LINK_INVALID`.
  static const invalidCaseId = '00000000-0000-4000-8000-000000000000';

  /// How many events there are in all.
  static const total = 26;

  static List<AdminEventResponse> build(DateTime now) {
    final events = <AdminEventResponse>[
      _event(
        number: 1,
        title: 'Board games at the cafe',
        organizer: aigerim,
        state: EventState.published,
        start: now.add(const Duration(days: 3)),
        category: 'Games',
        firstPublishedAt: now.subtract(const Duration(days: 2)),
        going: 6,
      ),
      _event(
        number: 2,
        title: 'Running club 5 km',
        organizer: marat,
        state: EventState.published,
        start: now.add(const Duration(days: 6)),
        category: 'Sport',
        postReviewFlagged: true,
        reasons: [AdminEventReviewReasonsItem.stopWordAmbiguous],
        reviewDueAt: now.add(const Duration(hours: 30)),
        firstPublishedAt: now.subtract(const Duration(days: 1)),
        going: 11,
      ),
      _event(
        number: 3,
        title: 'Private dinner for friends',
        organizer: dana,
        state: EventState.published,
        type: EventType.private,
        start: now.add(const Duration(days: 2)),
        category: 'Food',
        firstPublishedAt: now.subtract(const Duration(days: 3)),
        going: 4,
        address: 'Abay Avenue 150, flat 12, Almaty',
      ),
      _event(
        number: 4,
        title: 'Language exchange evening',
        organizer: aigerim,
        state: EventState.underReview,
        start: now.add(const Duration(days: 5)),
        category: 'Languages',
        alwaysReview: true,
        reasons: [
          AdminEventReviewReasonsItem.pilot,
          AdminEventReviewReasonsItem.twoPerson,
        ],
        requestedAt: now.subtract(const Duration(hours: 5)),
        targetDueAt: now.add(const Duration(hours: 19)),
        reviewDueAt: now.add(const Duration(hours: 43)),
        reviewCaseId: '20000000-0000-4000-8000-000000000001',
      ),
      _event(
        number: 5,
        title: 'Photo walk in the old town',
        organizer: marat,
        state: EventState.hidden,
        start: now.add(const Duration(days: 8)),
        category: 'Creative',
        reasons: [AdminEventReviewReasonsItem.stopWordAutoHidden],
        hiddenReason: 'A stop word matched the description.',
        firstPublishedAt: now.subtract(const Duration(days: 1)),
      ),
      _event(
        number: 6,
        title: 'Cooking meetup',
        organizer: dana,
        state: EventState.cancelled,
        start: now.add(const Duration(days: 1)),
        category: 'Food',
        firstPublishedAt: now.subtract(const Duration(days: 6)),
        cancellation: AdminEventCancellation(
          reasonCode: 'organizer_unavailable',
          reasonText: 'I am ill, sorry.',
          cancelledBy: AdminEventCancellationCancelledBy.organizer,
          countedInReputation: true,
          cancelledAt: now.subtract(const Duration(hours: 4)),
        ),
      ),
      _event(
        number: 7,
        title: 'Hiking to Kok Tobe',
        organizer: aigerim,
        state: EventState.completed,
        start: now.subtract(const Duration(hours: 33)),
        durationHours: 3,
        category: 'Sport',
        firstPublishedAt: now.subtract(const Duration(days: 9)),
        recordingStatus: RecordingStatus.notRecorded,
        going: 5,
      ),
      _event(
        number: 8,
        title: 'Yoga in the park',
        organizer: marat,
        state: EventState.completed,
        start: now.subtract(const Duration(hours: 6)),
        durationHours: 3,
        category: 'Sport',
        firstPublishedAt: now.subtract(const Duration(days: 7)),
        going: 8,
      ),
      _event(
        number: 9,
        title: 'Book club: short stories',
        organizer: dana,
        state: EventState.completed,
        start: now.subtract(const Duration(days: 5, hours: 3)),
        category: 'Books',
        firstPublishedAt: now.subtract(const Duration(days: 12)),
        recordingStatus: RecordingStatus.recorded,
        going: 6,
      ),
      _event(
        number: 10,
        title: 'Chess evening',
        organizer: aigerim,
        state: EventState.completed,
        start: now.subtract(const Duration(hours: 33)),
        durationHours: 3,
        category: 'Games',
        firstPublishedAt: now.subtract(const Duration(days: 8)),
        recordingStatus: RecordingStatus.recorded,
        going: 3,
      ),
      _event(
        number: 11,
        title: 'Untitled draft',
        organizer: marat,
        state: EventState.draft,
        start: now.add(const Duration(days: 12)),
        category: 'Other',
      ),
      _event(
        number: 12,
        title: 'Women only: pottery workshop',
        organizer: dana,
        state: EventState.underReview,
        start: now.add(const Duration(days: 9)),
        category: 'Creative',
        reasons: [AdminEventReviewReasonsItem.genderRestricted],
        requestedAt: now.subtract(const Duration(hours: 30)),
        targetDueAt: now.subtract(const Duration(hours: 6)),
        reviewDueAt: now.add(const Duration(hours: 18)),
        restriction: const AdminEventRestriction(
          ageMin: 25,
          ageMax: null,
          gender: AdminEventRestrictionGender.female,
          justification: 'A workshop for women, as the Organizer wrote.',
        ),
      ),
    ];
    for (var number = 13; number <= total; number++) {
      events.add(
        _event(
          number: number,
          title: 'Weekend meetup $number',
          organizer: [aigerim, marat, dana][number % 3],
          state: EventState.published,
          start: now.add(Duration(days: number)),
          category: 'Other',
          firstPublishedAt: now.subtract(const Duration(days: 2)),
          going: number % 7,
        ),
      );
    }
    return events;
  }

  static AdminEventResponse _event({
    required int number,
    required String title,
    required ({String id, String name}) organizer,
    required EventState state,
    required DateTime start,
    required String category,
    EventType type = EventType.public,
    int durationHours = 2,
    bool alwaysReview = false,
    bool postReviewFlagged = false,
    List<AdminEventReviewReasonsItem> reasons = const [],
    DateTime? requestedAt,
    DateTime? targetDueAt,
    DateTime? reviewDueAt,
    String? reviewCaseId,
    String? hiddenReason,
    DateTime? firstPublishedAt,
    AdminEventCancellation? cancellation,
    AdminEventRestriction? restriction,
    RecordingStatus recordingStatus = RecordingStatus.pending,
    int going = 0,
    String address = 'Dostyk Avenue 100, Almaty',
  }) {
    final startAt = start.toUtc();
    final endAt = startAt.add(Duration(hours: durationHours));
    final created = startAt.subtract(const Duration(days: 10));
    return AdminEventResponse(
      eventId: id(number),
      title: title,
      description: 'Come and join us: $title. Bring a friend.',
      type: type,
      state: state,
      category: CatalogItem(id: 'category-$category', name: category),
      languages: const [SpokenLanguage.ru, SpokenLanguage.kk],
      city: const CatalogItem(id: 'city-almaty', name: 'Almaty'),
      district: const CatalogItem(id: 'district-bostandyk', name: 'Bostandyk'),
      startAt: startAt,
      endAt: endAt,
      location: AdminEventLocation(
        placeId: type == EventType.public ? 'place-$number' : null,
        address: Address(
          text: address,
          point: const GeoPoint(lat: 43.238, lng: 76.945),
        ),
      ),
      meetingPoint: const AdminEventMeetingPoint(
        address: Address(
          text: 'By the main entrance',
          point: GeoPoint(lat: 43.2381, lng: 76.9451),
        ),
        note: 'Look for the green sign.',
      ),
      capacity: 12,
      joinPolicy: AdminEventResponseJoinPolicy.open,
      restriction: restriction,
      photos: const [],
      organizer: PersonRef(
        userId: organizer.id,
        displayName: organizer.name,
        avatar: null,
        isDeleted: false,
      ),
      counts: AdminEventCounts(
        goingCount: going,
        confirmedCount: going,
        waitlistCount: 0,
        pendingCount: 0,
      ),
      review: AdminEventReview(
        reasons: reasons,
        alwaysReview: alwaysReview,
        requestedAt: requestedAt,
        targetDueAt: targetDueAt,
        dueAt: reviewDueAt,
        postReviewFlagged: postReviewFlagged,
        reviewCaseId: reviewCaseId,
      ),
      returnReason: null,
      hiddenReason: hiddenReason,
      removedAt: null,
      cancellation: cancellation,
      recordingStatus: recordingStatus,
      firstPublishedAt: firstPublishedAt?.toUtc(),
      reviewRound: state == EventState.underReview ? 1 : 0,
      unpublishedByAccountStatus: false,
      createdAt: created,
      transitions: [
        AdminEventTransition(
          fromState: null,
          toState: EventState.draft,
          actorKind: AdminEventTransitionActorKind.organizer,
          actorId: organizer.id,
          caseId: null,
          reason: null,
          createdAt: created,
        ),
        if (state != EventState.draft)
          AdminEventTransition(
            fromState: EventState.draft,
            toState: state == EventState.underReview
                ? EventState.underReview
                : EventState.published,
            actorKind: AdminEventTransitionActorKind.system,
            actorId: null,
            caseId: null,
            reason: null,
            createdAt: created.add(const Duration(days: 1)),
          ),
        if (state == EventState.hidden)
          AdminEventTransition(
            fromState: EventState.published,
            toState: EventState.hidden,
            actorKind: AdminEventTransitionActorKind.system,
            actorId: null,
            caseId: null,
            reason: hiddenReason,
            createdAt: created.add(const Duration(days: 2)),
          ),
        if (state == EventState.cancelled)
          AdminEventTransition(
            fromState: EventState.published,
            toState: EventState.cancelled,
            actorKind: AdminEventTransitionActorKind.organizer,
            actorId: organizer.id,
            caseId: null,
            reason: cancellation?.reasonText,
            createdAt: cancellation?.cancelledAt ?? created,
          ),
        if (state == EventState.completed)
          AdminEventTransition(
            fromState: EventState.published,
            toState: EventState.completed,
            actorKind: AdminEventTransitionActorKind.system,
            actorId: null,
            caseId: null,
            reason: null,
            createdAt: endAt,
          ),
      ],
      changes: number == 2
          ? [
              AdminEventChange(
                changedFields: const ['title', 'start_at'],
                changedAt: startAt.subtract(const Duration(days: 1)),
                withinTwoHoursOfStart: false,
                countedAsCancellation: false,
              ),
            ]
          : const [],
    );
  }
}
