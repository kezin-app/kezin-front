import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:equatable/equatable.dart';

/// One earlier change of an event or one line of a snapshot's history.
final class CaseSnapshotLine extends Equatable {
  const CaseSnapshotLine({required this.text, this.at});

  final String text;
  final DateTime? at;

  @override
  List<Object?> get props => [text, at];
}

/// A message of the conversation around a reported message.
final class CaseSnapshotMessage extends Equatable {
  const CaseSnapshotMessage({
    required this.text,
    required this.isReported,
    this.senderName,
    this.sentAt,
  });

  final String text;
  final bool isReported;
  final String? senderName;
  final DateTime? sentAt;

  @override
  List<Object?> get props => [text, isReported, senderName, sentAt];
}

/// What the target snapshot's free-form `payload` says, read tolerantly:
/// the contract leaves the payload's shape to each target reader, so a
/// missing key is simply absent here (BRQ-11 S1 step 3, A7).
///
/// - event: [description], [startsAt], [placeName], [eventState],
///   [history];
/// - user, avatar, cover photo, photo: [about] (the photos are the
///   snapshot's images);
/// - message: [text] and the surrounding [messages];
/// - invitation: [text], [senderName], [eventTitle].
final class CaseSnapshotDetails extends Equatable {
  const CaseSnapshotDetails({
    this.description,
    this.startsAt,
    this.placeName,
    this.about,
    this.text,
    this.senderName,
    this.eventTitle,
    this.eventState,
    this.history = const [],
    this.messages = const [],
  });

  static const empty = CaseSnapshotDetails();

  final String? description;
  final DateTime? startsAt;
  final String? placeName;
  final String? about;
  final String? text;
  final String? senderName;
  final String? eventTitle;

  /// The event's state when it was reported (`published`, `hidden`, ...);
  /// an action on the event carries it as `expected_target_state`.
  final String? eventState;
  final List<CaseSnapshotLine> history;
  final List<CaseSnapshotMessage> messages;

  /// Whether the payload gave nothing to show.
  bool get isEmpty => this == empty;

  @override
  List<Object?> get props => [
    description,
    startsAt,
    placeName,
    about,
    text,
    senderName,
    eventTitle,
    eventState,
    history,
    messages,
  ];
}

/// The target as it was when it was reported (`AdminReportTargetSnapshot`).
final class CaseTargetSnapshot extends Equatable {
  const CaseTargetSnapshot({
    required this.title,
    required this.details,
    required this.images,
    required this.capturedAt,
    required this.isRemoved,
  });

  final String title;
  final CaseSnapshotDetails details;
  final List<CaseImage> images;
  final DateTime capturedAt;

  /// The content has been removed since; the snapshot is all that is left.
  final bool isRemoved;

  @override
  List<Object?> get props => [title, details, images, capturedAt, isRemoved];
}

/// What was reported (`AdminReportTarget`).
final class CaseTarget extends Equatable {
  const CaseTarget({
    required this.type,
    this.id,
    this.owner,
    this.snapshot,
  });

  final ReportTargetType type;
  final String? id;
  final CasePerson? owner;
  final CaseTargetSnapshot? snapshot;

  @override
  List<Object?> get props => [type, id, owner, snapshot];
}
