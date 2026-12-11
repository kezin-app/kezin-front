import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_kind.dart';

/// The localized names of request types and statuses (BRQ-02 S8). A key the
/// client does not know reads generically, so new types and states reach the
/// list without changing the screen (S8 step 5).
extension RequestLabels on ClientProfileLocalizations {
  String requestTypeLabel(String type) => switch (type) {
    'appeal' => requestTypeAppeal,
    'join_request' => requestTypeJoinRequest,
    'export' => requestTypeExport,
    'report' => requestTypeReport,
    'moderation_decision' => requestTypeModerationDecision,
    _ => requestTypeOther,
  };

  String requestStatusLabel(String statusDetail) => switch (statusDetail) {
    'pending' => requestStatusPending,
    'approved' => requestStatusApproved,
    'approved_waitlisted' => requestStatusApprovedWaitlisted,
    'declined' => requestStatusDeclined,
    'expired' => requestStatusExpired,
    'cancelled' => requestStatusCancelled,
    'under_review' => requestStatusUnderReview,
    'upheld' => requestStatusUpheld,
    'rejected' => requestStatusRejected,
    'resolved' => requestStatusResolved,
    'received' => requestStatusReceived,
    'in_review' => requestStatusInReview,
    'answered' => requestStatusAnswered,
    'closed' => requestStatusClosed,
    'preparing' => requestStatusPreparing,
    'ready' => requestStatusReady,
    'applied' => requestStatusApplied,
    'appealed' => requestStatusAppealed,
    'lifted' => requestStatusLifted,
    _ => requestStatusOther,
  };

  /// The button text of an action a request offers.
  String requestActionLabel(RequestActionKind kind) => switch (kind) {
    RequestActionKind.cancelJoinRequest => requestActionCancelRequest,
    RequestActionKind.downloadExport => requestActionDownload,
    RequestActionKind.openReply => requestActionOpenReply,
    RequestActionKind.appeal => requestActionAppeal,
  };
}
