import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';

/// The server writes actions, modules and object types as codes; staff read
/// names (BRQ-13 R6). A code this app does not know yet is shown as it is.
extension LogCodeLabelsX on AdminComplianceLocalizations {
  String logActionName(String code) => switch (code) {
    'app_configs.calendar_day.updated' => logActionAppConfigsCalendarDayUpdated,
    'app_configs.maintenance_window.updated' =>
      logActionAppConfigsMaintenanceWindowUpdated,
    'app_configs.parameter.updated' => logActionAppConfigsParameterUpdated,
    'app_configs.version.updated' => logActionAppConfigsVersionUpdated,
    'attendances.record.added' => logActionAttendancesRecordAdded,
    'attendances.record.removed' => logActionAttendancesRecordRemoved,
    'auth.staff.signed_in' => logActionAuthStaffSignedIn,
    'auth.staff.locked' => logActionAuthStaffLocked,
    'incidents.incident.create' => logActionIncidentsIncidentCreate,
    'incidents.incident.record_step' => logActionIncidentsIncidentRecordStep,
    'incidents.incident.notify_users' => logActionIncidentsIncidentNotifyUsers,
    'incidents.incident.close' => logActionIncidentsIncidentClose,
    'legal_documents.version.created' => logActionLegalDocumentsVersionCreated,
    'legal_documents.version.text_updated' =>
      logActionLegalDocumentsVersionTextUpdated,
    'legal_documents.version.announced' =>
      logActionLegalDocumentsVersionAnnounced,
    'legal_documents.version.published' =>
      logActionLegalDocumentsVersionPublished,
    'media.place_photo.reserved' => logActionMediaPlacePhotoReserved,
    'media.place_photo.completed' => logActionMediaPlacePhotoCompleted,
    'notifications.staff_alert.mark_read' =>
      logActionNotificationsStaffAlertMarkRead,
    'notifications.staff_push_token.register' =>
      logActionNotificationsStaffPushTokenRegister,
    'notifications.staff_push_token.delete' =>
      logActionNotificationsStaffPushTokenDelete,
    'places.place.create' => logActionPlacesPlaceCreate,
    'places.place.update' => logActionPlacesPlaceUpdate,
    'places.place.archive' => logActionPlacesPlaceArchive,
    'places.place.restore' => logActionPlacesPlaceRestore,
    'reports.case.register' => logActionReportsCaseRegister,
    'reports.case.triage' => logActionReportsCaseTriage,
    'reports.case.assign' => logActionReportsCaseAssign,
    'reports.case.reply' => logActionReportsCaseReply,
    'reports.case.appeal_decision' => logActionReportsCaseAppealDecision,
    'reports.case.record_police_report' =>
      logActionReportsCaseRecordPoliceReport,
    'reports.age_check.resolve' => logActionReportsAgeCheckResolve,
    'reports.invitation_file.resolve' => logActionReportsInvitationFileResolve,
    'reports.stop_word.create' => logActionReportsStopWordCreate,
    'reports.stop_word.update' => logActionReportsStopWordUpdate,
    'reports.stop_word.archive' => logActionReportsStopWordArchive,
    'reports.moderation_action.applied' =>
      logActionReportsModerationActionApplied,
    'reports.action.approve_event' => logActionReportsActionApproveEvent,
    'reports.action.decline_event' => logActionReportsActionDeclineEvent,
    'reports.action.hide_content' => logActionReportsActionHideContent,
    'reports.action.remove_content' => logActionReportsActionRemoveContent,
    'reports.action.hide_profile_photo' =>
      logActionReportsActionHideProfilePhoto,
    'reports.action.unpublish_event' => logActionReportsActionUnpublishEvent,
    'reports.action.cancel_event' => logActionReportsActionCancelEvent,
    'reports.action.warn' => logActionReportsActionWarn,
    'reports.action.restrict' => logActionReportsActionRestrict,
    'reports.action.suspend' => logActionReportsActionSuspend,
    'reports.action.ban' => logActionReportsActionBan,
    'reports.action.restore' => logActionReportsActionRestore,
    'reports.action.lift_automated_decision' =>
      logActionReportsActionLiftAutomatedDecision,
    'users.age_review.decided' => logActionUsersAgeReviewDecided,
    'users.commercial_badge.set' => logActionUsersCommercialBadgeSet,
    'users.data_subject_request.created' =>
      logActionUsersDataSubjectRequestCreated,
    'users.data_subject_request.verified' =>
      logActionUsersDataSubjectRequestVerified,
    'users.data_subject_request.executed' =>
      logActionUsersDataSubjectRequestExecuted,
    'users.legal_hold.placed' => logActionUsersLegalHoldPlaced,
    'users.legal_hold.released' => logActionUsersLegalHoldReleased,
    'users.staff_account.created' => logActionUsersStaffAccountCreated,
    'users.staff_account.disabled' => logActionUsersStaffAccountDisabled,
    'users.staff_account.enabled' => logActionUsersStaffAccountEnabled,
    'users.staff_account.role_changed' => logActionUsersStaffAccountRoleChanged,
    'users.staff_account.sessions_revoked' =>
      logActionUsersStaffAccountSessionsRevoked,
    'users.staff_account.setup_link_reissued' =>
      logActionUsersStaffAccountSetupLinkReissued,
    _ => code,
  };

  String logModuleName(String code) => switch (code) {
    'analytics' => logModuleAnalytics,
    'app_configs' => logModuleAppConfigs,
    'attendances' => logModuleAttendances,
    'audits' => logModuleAudits,
    'auth' => logModuleAuth,
    'incidents' => logModuleIncidents,
    'legal_documents' => logModuleLegalDocuments,
    'media' => logModuleMedia,
    'notifications' => logModuleNotifications,
    'places' => logModulePlaces,
    'reports' => logModuleReports,
    'users' => logModuleUsers,
    _ => code,
  };

  String logObjectName(String code) => switch (code) {
    'age_review' => logObjectAgeReview,
    'analytics_kz_user_counts' => logObjectAnalyticsKzUserCounts,
    'analytics_metrics' => logObjectAnalyticsMetrics,
    'app_parameter' => logObjectAppParameter,
    'app_version' => logObjectAppVersion,
    'attendance_record' => logObjectAttendanceRecord,
    'audit_access_log' => logObjectAuditAccessLog,
    'audit_entry' => logObjectAuditEntry,
    'calendar_day' => logObjectCalendarDay,
    'event' => logObjectEvent,
    'incident' => logObjectIncident,
    'legal_document_version' => logObjectLegalDocumentVersion,
    'maintenance_window' => logObjectMaintenanceWindow,
    'media' => logObjectMedia,
    'moderation_action' => logObjectModerationAction,
    'place' => logObjectPlace,
    'report_case' => logObjectReportCase,
    'report_case_group' => logObjectReportCaseGroup,
    'staff_account' => logObjectStaffAccount,
    'staff_alert' => logObjectStaffAlert,
    'staff_push_token' => logObjectStaffPushToken,
    'staff_session' => logObjectStaffSession,
    'stop_word' => logObjectStopWord,
    'user' => logObjectUser,
    _ => code,
  };
}
