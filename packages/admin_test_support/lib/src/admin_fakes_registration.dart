// The fakes and the data source contracts live in the modules' src trees;
// this test-only package reaches them on purpose.
// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_analytics/src/common/data/datasources/analytics_category_remote_data_source.dart';
import 'package:admin_analytics/src/features/funnel/data/datasources/funnel_remote_data_source.dart';
import 'package:admin_analytics/src/features/metrics/data/datasources/metrics_remote_data_source.dart';
import 'package:admin_analytics/src/features/user_counts/data/datasources/user_counts_remote_data_source.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/password_setup/data/datasources/password_setup_remote_data_source.dart';
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart';
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart';
import 'package:admin_compliance/src/features/access_log/data/datasources/access_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/action_log/data/datasources/action_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/app_config/data/datasources/app_config_remote_data_source.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:admin_compliance/src/features/legal_documents/data/datasources/legal_document_remote_data_source.dart';
import 'package:admin_compliance/src/features/server_config/data/datasources/server_config_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart';
import 'package:admin_moderation/src/features/age_reviews/data/datasources/age_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/action_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/age_check_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/appeal_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/automated_decision_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/event_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/invitation_file_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/police_report_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/case_registration_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart';
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/staff_alert_remote_data_source.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/datasources/staff_push_token_remote_data_source.dart';
import 'package:admin_moderation/src/features/stop_words/data/datasources/stop_word_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_form_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_media_remote_data_source.dart';
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart';
import 'package:admin_places/src/features/places/data/datasources/place_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/datasources/fake_analytics_category_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/features/funnel/data/datasources/fake_funnel_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/features/metrics/data/datasources/fake_metrics_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/features/user_counts/data/datasources/fake_user_counts_remote_data_source.dart';
import 'package:admin_test_support/src/admin_auth/common/data/fakes/fake_staff_auth_server.dart';
import 'package:admin_test_support/src/admin_auth/features/password_setup/data/datasources/fake_password_setup_remote_data_source.dart';
import 'package:admin_test_support/src/admin_auth/features/sign_in/data/datasources/fake_sign_in_remote_data_source.dart';
import 'package:admin_test_support/src/admin_auth/features/staff_session/data/datasources/fake_staff_session_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/access_log/data/datasources/fake_access_log_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/action_log/data/datasources/fake_action_log_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/app_config/data/datasources/fake_app_config_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/legal_documents/data/datasources/fake_legal_document_remote_data_source.dart';
import 'package:admin_test_support/src/admin_compliance/features/server_config/data/datasources/fake_server_config_remote_data_source.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_attendance_remote_data_source.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_event_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_assignments.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_invitation_files.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_police_reports.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_registered_cases.dart';
import 'package:admin_test_support/src/admin_moderation/features/age_reviews/data/datasources/fake_age_review_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_age_check_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_appeal_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_assignable_staff_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_automated_decision_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_event_review_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_invitation_file_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_police_report_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_case_registration_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/staff_alerts/data/datasources/fake_staff_alert_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/staff_alerts/web_push/data/datasources/fake_staff_push_token_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/stop_words/data/datasources/fake_stop_word_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_form_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_media_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_reference_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/places/data/datasources/fake_place_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/admin_users/features/account_deletions/data/datasources/fake_account_deletion_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/data_requests/data/datasources/fake_data_request_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/staff_accounts/data/datasources/fake_staff_account_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_commercial_badge_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_legal_hold_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_tab_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_search/data/datasources/fake_user_search_remote_data_source.dart';
import 'package:admin_users/src/features/account_deletions/data/datasources/account_deletion_remote_data_source.dart';
import 'package:admin_users/src/features/data_requests/data/datasources/data_request_remote_data_source.dart';
import 'package:admin_users/src/features/staff_accounts/data/datasources/staff_account_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/commercial_badge_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/legal_hold_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_tab_remote_data_source.dart';
import 'package:admin_users/src/features/user_search/data/datasources/user_search_remote_data_source.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/admin_navigation.dart';

/// Registers the seeded fakes of every admin module in [sl] in place of the
/// real data sources the module containers registered. Call it after the
/// modules' `init`: nothing resolves a data source while they start (every
/// real one is a lazy singleton), so the fakes replace them before first use.
Future<void> registerAdminFakes(GetIt sl) async {
  await registerAdminAuthFakes(sl);
  await registerAdminEventsFakes(sl);
  await registerAdminModerationFakes(sl);
  await registerAdminComplianceFakes(sl);
  await registerAdminAnalyticsFakes(sl);
  await registerAdminUsersFakes(sl);
  await registerAdminPlacesFakes(sl);
}

/// The `admin_auth` fakes, on one [FakeStaffAuthServer].
Future<void> registerAdminAuthFakes(GetIt sl) async {
  await _replace<FakeStaffAuthServer>(sl, FakeStaffAuthServer.new);
  await _replace<SignInRemoteDataSource>(
    sl,
    () => FakeSignInRemoteDataSource(sl<FakeStaffAuthServer>()),
  );
  await _replace<PasswordSetupRemoteDataSource>(
    sl,
    FakePasswordSetupRemoteDataSource.new,
  );
  await _replace<StaffSessionRemoteDataSource>(
    sl,
    () => FakeStaffSessionRemoteDataSource(
      sl<FakeStaffAuthServer>(),
      sl<StaffAccessTokenStore>(),
    ),
  );
}

/// The `admin_events` fakes, on one [FakeEventStore].
Future<void> registerAdminEventsFakes(GetIt sl) async {
  await _replace<FakeEventStore>(sl, FakeEventStore.new);
  await _replace<EventRemoteDataSource>(
    sl,
    () => FakeEventRemoteDataSource(sl<FakeEventStore>()),
  );
  await _replace<AttendanceRemoteDataSource>(
    sl,
    () => FakeAttendanceRemoteDataSource(
      sl<FakeEventStore>(),
      sl<AdminStaffSessionContract>(),
    ),
  );
}

/// The `admin_moderation` fakes, on one set of seeded case stores.
Future<void> registerAdminModerationFakes(GetIt sl) async {
  await _replace<FakeCaseAssignments>(sl, FakeCaseAssignments.new);
  await _replace<FakeInvitationFiles>(sl, FakeInvitationFiles.new);
  await _replace<FakeRegisteredCases>(sl, FakeRegisteredCases.new);
  await _replace<FakeAppeals>(sl, FakeAppeals.new);
  await _replace<FakeCaseActions>(sl, FakeCaseActions.new);
  await _replace<FakeCaseReplies>(sl, FakeCaseReplies.new);
  await _replace<FakeCaseTriage>(sl, FakeCaseTriage.new);
  await _replace<FakeEventReviews>(sl, FakeEventReviews.new);
  await _replace<FakePoliceReports>(sl, FakePoliceReports.new);
  AdminStaffSessionContract session() => sl<AdminStaffSessionContract>();
  await _replace<QueueRemoteDataSource>(
    sl,
    () => FakeQueueRemoteDataSource(
      sl<FakeCaseAssignments>(),
      sl<FakeCaseTriage>(),
      sl<FakeCaseReplies>(),
      sl<FakeEventReviews>(),
      sl<FakeAppeals>(),
      sl<FakeRegisteredCases>(),
    ),
  );
  await _replace<StaffPushTokenRemoteDataSource>(
    sl,
    () => FakeStaffPushTokenRemoteDataSource(session()),
  );
  await _replace<AssignableStaffRemoteDataSource>(
    sl,
    FakeAssignableStaffRemoteDataSource.new,
  );
  await _replace<AgeReviewRemoteDataSource>(
    sl,
    () => FakeAgeReviewRemoteDataSource(session()),
  );
  await _replace<StopWordRemoteDataSource>(
    sl,
    () => FakeStopWordRemoteDataSource(session()),
  );
  await _replace<StaffAlertRemoteDataSource>(
    sl,
    () => FakeStaffAlertRemoteDataSource(session()),
  );
  await _replace<CaseRemoteDataSource>(
    sl,
    () => FakeCaseRemoteDataSource(
      sl<FakeCaseAssignments>(),
      sl<FakeCaseTriage>(),
      sl<FakeCaseActions>(),
      sl<FakeCaseReplies>(),
      sl<FakeEventReviews>(),
      sl<FakeAppeals>(),
      sl<FakeRegisteredCases>(),
      sl<FakePoliceReports>(),
    ),
  );
  await _replace<AutomatedDecisionRemoteDataSource>(
    sl,
    () => FakeAutomatedDecisionRemoteDataSource(sl<FakeAppeals>()),
  );
  await _replace<EventReviewRemoteDataSource>(
    sl,
    () => FakeEventReviewRemoteDataSource(sl<FakeEventReviews>()),
  );
  await _replace<CaseRegistrationRemoteDataSource>(
    sl,
    () => FakeCaseRegistrationRemoteDataSource(sl<FakeRegisteredCases>()),
  );
  await _replace<PoliceReportRemoteDataSource>(
    sl,
    () => FakePoliceReportRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakePoliceReports>(),
      session(),
    ),
  );
  await _replace<ReplyRemoteDataSource>(
    sl,
    () => FakeReplyRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakeCaseReplies>(),
      session(),
    ),
  );
  await _replace<AppealRemoteDataSource>(
    sl,
    () => FakeAppealRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakeAppeals>(),
      sl<FakeCaseActions>(),
      session(),
    ),
  );
  await _replace<ActionRemoteDataSource>(
    sl,
    () => FakeActionRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakeCaseActions>(),
      sl<FakeEventReviews>(),
      sl<FakeAppeals>(),
      session(),
    ),
  );
  await _replace<AgeCheckRemoteDataSource>(
    sl,
    () => FakeAgeCheckRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakeCaseActions>(),
      session(),
    ),
  );
  await _replace<InvitationFileRemoteDataSource>(
    sl,
    () => FakeInvitationFileRemoteDataSource(
      sl<CaseRemoteDataSource>(),
      sl<FakeInvitationFiles>(),
      sl<FakeCaseReplies>(),
      session(),
    ),
  );
}

/// The `admin_compliance` fakes.
Future<void> registerAdminComplianceFakes(GetIt sl) async {
  AdminStaffSessionContract session() => sl<AdminStaffSessionContract>();
  await _replace<AccessLogRemoteDataSource>(
    sl,
    () => FakeAccessLogRemoteDataSource(session()),
  );
  await _replace<ServerConfigRemoteDataSource>(
    sl,
    () => FakeServerConfigRemoteDataSource(session()),
  );
  await _replace<IncidentRemoteDataSource>(
    sl,
    () => FakeIncidentRemoteDataSource(session()),
  );
  await _replace<AppConfigRemoteDataSource>(
    sl,
    () => FakeAppConfigRemoteDataSource(session()),
  );
  await _replace<ActionLogRemoteDataSource>(
    sl,
    () => FakeActionLogRemoteDataSource(session()),
  );
  await _replace<LegalDocumentRemoteDataSource>(
    sl,
    () => FakeLegalDocumentRemoteDataSource(session()),
  );
}

/// The `admin_analytics` fakes.
Future<void> registerAdminAnalyticsFakes(GetIt sl) async {
  AdminStaffSessionContract session() => sl<AdminStaffSessionContract>();
  await _replace<MetricsRemoteDataSource>(
    sl,
    () => FakeMetricsRemoteDataSource(session()),
  );
  await _replace<UserCountsRemoteDataSource>(
    sl,
    () => FakeUserCountsRemoteDataSource(session()),
  );
  await _replace<FunnelRemoteDataSource>(
    sl,
    () => FakeFunnelRemoteDataSource(session()),
  );
  await _replace<AnalyticsCategoryRemoteDataSource>(
    sl,
    () => const FakeAnalyticsCategoryRemoteDataSource(),
  );
}

/// The `admin_users` fakes, on one [FakeUsersStore].
Future<void> registerAdminUsersFakes(GetIt sl) async {
  AdminStaffSessionContract session() => sl<AdminStaffSessionContract>();
  await _replace<FakeUsersStore>(sl, FakeUsersStore.new);
  await _replace<LegalHoldRemoteDataSource>(
    sl,
    () => FakeLegalHoldRemoteDataSource(session(), sl<FakeUsersStore>()),
  );
  await _replace<AccountDeletionRemoteDataSource>(
    sl,
    () => FakeAccountDeletionRemoteDataSource(session(), sl<FakeUsersStore>()),
  );
  await _replace<CommercialBadgeRemoteDataSource>(
    sl,
    () => FakeCommercialBadgeRemoteDataSource(session(), sl<FakeUsersStore>()),
  );
  await _replace<UserProfileRemoteDataSource>(
    sl,
    () => FakeUserProfileRemoteDataSource(session(), sl<FakeUsersStore>()),
  );
  await _replace<StaffAccountRemoteDataSource>(
    sl,
    () => FakeStaffAccountRemoteDataSource(session()),
  );
  await _replace<DataRequestRemoteDataSource>(
    sl,
    () => FakeDataRequestRemoteDataSource(session(), sl<FakeUsersStore>()),
  );
  await _replace<UserTabRemoteDataSource>(sl, FakeUserTabRemoteDataSource.new);
  await _replace<UserSearchRemoteDataSource>(
    sl,
    FakeUserSearchRemoteDataSource.new,
  );
}

/// The `admin_places` fakes, on one [FakePlaceCatalog].
Future<void> registerAdminPlacesFakes(GetIt sl) async {
  await _replace<FakePlaceCatalog>(sl, FakePlaceCatalog.new);
  await _replace<PlaceRemoteDataSource>(
    sl,
    () => FakePlaceRemoteDataSource(sl<FakePlaceCatalog>()),
  );
  await _replace<PlaceMediaRemoteDataSource>(
    sl,
    () => FakePlaceMediaRemoteDataSource(sl<FakePlaceCatalog>()),
  );
  await _replace<PlaceFormRemoteDataSource>(
    sl,
    () => FakePlaceFormRemoteDataSource(
      sl<FakePlaceCatalog>(),
      sl<AdminStaffSessionContract>(),
    ),
  );
  await _replace<PlaceReferenceRemoteDataSource>(
    sl,
    FakePlaceReferenceRemoteDataSource.new,
  );
}

/// Drops what [sl] holds for [T], if anything, and registers [create] lazily.
Future<void> _replace<T extends Object>(GetIt sl, T Function() create) async {
  if (sl.isRegistered<T>()) await sl.unregister<T>();
  sl.registerLazySingleton<T>(create);
}
