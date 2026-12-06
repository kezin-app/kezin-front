import 'package:shared/src/common/navigation/client_route_contract.dart';

/// What a report is about (BRQ-11 4.7, A12). The images are identified by
/// their media id.
enum ReportTargetKind {
  event,
  user,
  avatar,
  coverPhoto,
  photo,
  message,

  /// Kezin itself ("Report a problem" in Settings); no target id.
  platform,
}

/// Opens the report of [kind] (BRQ-11 S1, BRQ-09 S2): from the event page,
/// a profile, an event photo, a chat message or Settings. A signed-in user
/// sees the report form; a guest sees the complaint channel (Story 111.2).
/// The safety module owns the screens; the client app registers the opener.
/// The caller never offers it for the user's own content (BRQ-11 A6).
class ReportRouteContract extends ClientRouteContract {
  const ReportRouteContract({
    required this.kind,
    this.targetId,
    this.subject,
    this.authorId,
    this.authorName,
  }) : assert(
         kind == ReportTargetKind.platform || targetId != null,
         'A report about something needs its id',
       );

  /// A report about Kezin itself.
  const ReportRouteContract.platform()
    : kind = ReportTargetKind.platform,
      targetId = null,
      subject = null,
      authorId = null,
      authorName = null;

  final ReportTargetKind kind;
  final String? targetId;

  /// A short label of the target shown in the form, for example the event
  /// title or the person's name.
  final String? subject;

  /// For a chat message: the author, who "Also block this user" refers to
  /// (BRQ-09 A8).
  final String? authorId;
  final String? authorName;

  @override
  List<Object?> get props => [kind, targetId, subject, authorId, authorName];
}
