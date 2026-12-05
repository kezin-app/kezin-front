import 'package:equatable/equatable.dart';

/// The caller's role on an event of My events (BRQ-08 S1).
enum PlanRole { participant, organizer }

/// The participant status of an item (BRQ-08 R1, Q-PLANS-2).
enum PlanStatus { going, waitlisted, pending, attended, missed, unrecorded }

/// The next action of an item (BRQ-08 S1 step 1).
enum PlanNextAction { none, confirmAttendance, showQr, scanQr, checkOff }

/// The check-off status of an own past event (BRQ-08 R2).
enum PlanCheckOff { open, recorded, notRecorded }

/// The chat entry of an item (BRQ-08 S1 step 3, A10): only on items whose
/// chat the user can open. [unreadCount] is the server's count when the list
/// was read; null for a read-only chat (BRQ-09 R3), which shows no count.
class PlanChat extends Equatable {
  const PlanChat({required this.readOnly, this.unreadCount});

  final bool readOnly;
  final int? unreadCount;

  @override
  List<Object?> get props => [readOnly, unreadCount];
}

/// One event of My events, or the Draft of this device (BRQ-08 S1).
class PlanItem extends Equatable {
  const PlanItem({
    required this.eventId,
    required this.title,
    required this.role,
    required this.nextAction,
    this.state = 'published',
    this.startAt,
    this.endAt,
    this.coverUrl,
    this.coverAlt,
    this.placeName,
    this.status,
    this.waitlistPosition,
    this.checkOff,
    this.cancellationReason,
    this.chat,
    this.isDeviceDraft = false,
  });

  /// The Draft of this device: no server event yet.
  const PlanItem.deviceDraft({required String title, DateTime? startAt})
    : this(
        eventId: '',
        title: title,
        role: PlanRole.organizer,
        nextAction: PlanNextAction.none,
        state: 'draft',
        startAt: startAt,
        isDeviceDraft: true,
      );

  final String eventId;
  final String title;

  /// The event state (`draft`, `under_review`, `published`, `cancelled`,
  /// ...), read as a plain string so an unknown value never fails the list.
  final String state;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? coverUrl;
  final String? coverAlt;

  /// The place text allowed for the caller (BRQ-08 R5); null otherwise.
  final String? placeName;
  final PlanRole role;

  /// Null for the Organizer's items.
  final PlanStatus? status;
  final int? waitlistPosition;
  final PlanCheckOff? checkOff;
  final PlanNextAction nextAction;
  final String? cancellationReason;

  /// Null when the item has no chat entry (waitlisted, pending, Draft).
  final PlanChat? chat;
  final bool isDeviceDraft;

  bool get isCancelled => state == 'cancelled';

  @override
  List<Object?> get props => [
    eventId,
    title,
    state,
    startAt,
    endAt,
    coverUrl,
    coverAlt,
    placeName,
    role,
    status,
    waitlistPosition,
    checkOff,
    nextAction,
    cancellationReason,
    chat,
    isDeviceDraft,
  ];
}

/// The two lists of My events (BRQ-08 S1 steps 1-2).
enum PlanSection { upcoming, past }

/// A list of My events; [fromCache] is true when the network failed and the
/// last list of this session is shown (BRQ-08 A9).
class MyEventsList extends Equatable {
  const MyEventsList({required this.items, this.fromCache = false});

  final List<PlanItem> items;
  final bool fromCache;

  @override
  List<Object?> get props => [items, fromCache];
}
