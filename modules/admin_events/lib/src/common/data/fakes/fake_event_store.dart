import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/common/data/fakes/fake_event_seed.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// The events of the fake server, shared by the fake event lookup and the
/// fake attendance operations so a correction that changes the recording
/// status shows on the event card too (BRQ-13 S7 step 3, A21).
@singleton
class FakeEventStore {
  FakeEventStore() : this.withClock(DateTime.now);

  @visibleForTesting
  FakeEventStore.withClock(this.now)
    : _events = FakeEventSeed.build(now().toUtc());

  /// The clock of the fake server.
  final DateTime Function() now;
  final List<AdminEventResponse> _events;

  List<AdminEventResponse> get events => List.unmodifiable(_events);

  AdminEventResponse? find(String eventId) {
    final index = _events.indexWhere((event) => event.eventId == eventId);
    return index < 0 ? null : _events[index];
  }

  /// The server recomputes the recording status from the participant
  /// records only (BRQ-13 A21).
  void setRecordingStatus(String eventId, RecordingStatus status) {
    final index = _events.indexWhere((event) => event.eventId == eventId);
    if (index < 0) return;
    final event = _events[index];
    _events[index] = AdminEventResponse(
      eventId: event.eventId,
      title: event.title,
      description: event.description,
      type: event.type,
      state: event.state,
      category: event.category,
      languages: event.languages,
      city: event.city,
      district: event.district,
      startAt: event.startAt,
      endAt: event.endAt,
      location: event.location,
      meetingPoint: event.meetingPoint,
      capacity: event.capacity,
      joinPolicy: event.joinPolicy,
      restriction: event.restriction,
      photos: event.photos,
      organizer: event.organizer,
      counts: event.counts,
      review: event.review,
      returnReason: event.returnReason,
      hiddenReason: event.hiddenReason,
      removedAt: event.removedAt,
      cancellation: event.cancellation,
      recordingStatus: status,
      firstPublishedAt: event.firstPublishedAt,
      reviewRound: event.reviewRound,
      unpublishedByAccountStatus: event.unpublishedByAccountStatus,
      createdAt: event.createdAt,
      transitions: event.transitions,
      changes: event.changes,
    );
  }
}
