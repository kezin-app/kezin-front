// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_moderation/src/common/data/fakes/fake_appeals.dart'
    as _i140;
import 'package:admin_moderation/src/common/data/fakes/fake_case_actions.dart'
    as _i91;
import 'package:admin_moderation/src/common/data/fakes/fake_case_assignments.dart'
    as _i694;
import 'package:admin_moderation/src/common/data/fakes/fake_case_replies.dart'
    as _i1018;
import 'package:admin_moderation/src/common/data/fakes/fake_case_triage.dart'
    as _i759;
import 'package:admin_moderation/src/common/data/fakes/fake_event_reviews.dart'
    as _i760;
import 'package:admin_moderation/src/common/data/fakes/fake_invitation_files.dart'
    as _i878;
import 'package:admin_moderation/src/common/data/fakes/fake_police_reports.dart'
    as _i266;
import 'package:admin_moderation/src/common/data/fakes/fake_registered_cases.dart'
    as _i494;
import 'package:admin_moderation/src/features/age_reviews/data/datasources/age_review_remote_data_source.dart'
    as _i566;
import 'package:admin_moderation/src/features/age_reviews/data/datasources/fake_age_review_remote_data_source.dart'
    as _i977;
import 'package:admin_moderation/src/features/age_reviews/data/repositories/age_review_repository_impl.dart'
    as _i106;
import 'package:admin_moderation/src/features/age_reviews/domain/repositories/age_review_repository.dart'
    as _i706;
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/decide_age_review_use_case.dart'
    as _i556;
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/list_age_reviews_use_case.dart'
    as _i36;
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_review_decision/age_review_decision_bloc.dart'
    as _i56;
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_reviews/age_reviews_bloc.dart'
    as _i196;
import 'package:admin_moderation/src/features/case/data/datasources/action_remote_data_source.dart'
    as _i240;
import 'package:admin_moderation/src/features/case/data/datasources/age_check_remote_data_source.dart'
    as _i213;
import 'package:admin_moderation/src/features/case/data/datasources/appeal_remote_data_source.dart'
    as _i355;
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart'
    as _i327;
import 'package:admin_moderation/src/features/case/data/datasources/automated_decision_remote_data_source.dart'
    as _i755;
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart'
    as _i210;
import 'package:admin_moderation/src/features/case/data/datasources/event_review_remote_data_source.dart'
    as _i619;
import 'package:admin_moderation/src/features/case/data/datasources/fake_action_remote_data_source.dart'
    as _i1008;
import 'package:admin_moderation/src/features/case/data/datasources/fake_age_check_remote_data_source.dart'
    as _i124;
import 'package:admin_moderation/src/features/case/data/datasources/fake_appeal_remote_data_source.dart'
    as _i638;
import 'package:admin_moderation/src/features/case/data/datasources/fake_automated_decision_remote_data_source.dart'
    as _i1058;
import 'package:admin_moderation/src/features/case/data/datasources/fake_case_remote_data_source.dart'
    as _i642;
import 'package:admin_moderation/src/features/case/data/datasources/fake_event_review_remote_data_source.dart'
    as _i179;
import 'package:admin_moderation/src/features/case/data/datasources/fake_invitation_file_remote_data_source.dart'
    as _i70;
import 'package:admin_moderation/src/features/case/data/datasources/fake_police_report_remote_data_source.dart'
    as _i451;
import 'package:admin_moderation/src/features/case/data/datasources/fake_reply_remote_data_source.dart'
    as _i512;
import 'package:admin_moderation/src/features/case/data/datasources/invitation_file_remote_data_source.dart'
    as _i410;
import 'package:admin_moderation/src/features/case/data/datasources/police_report_remote_data_source.dart'
    as _i265;
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart'
    as _i967;
import 'package:admin_moderation/src/features/case/data/repositories/action_repository_impl.dart'
    as _i585;
import 'package:admin_moderation/src/features/case/data/repositories/age_check_repository_impl.dart'
    as _i886;
import 'package:admin_moderation/src/features/case/data/repositories/appeal_repository_impl.dart'
    as _i657;
import 'package:admin_moderation/src/features/case/data/repositories/automated_decision_repository_impl.dart'
    as _i1038;
import 'package:admin_moderation/src/features/case/data/repositories/case_repository_impl.dart'
    as _i1011;
import 'package:admin_moderation/src/features/case/data/repositories/event_review_repository_impl.dart'
    as _i802;
import 'package:admin_moderation/src/features/case/data/repositories/invitation_file_repository_impl.dart'
    as _i784;
import 'package:admin_moderation/src/features/case/data/repositories/police_report_repository_impl.dart'
    as _i945;
import 'package:admin_moderation/src/features/case/data/repositories/reply_repository_impl.dart'
    as _i624;
import 'package:admin_moderation/src/features/case/domain/repositories/action_repository.dart'
    as _i157;
import 'package:admin_moderation/src/features/case/domain/repositories/age_check_repository.dart'
    as _i586;
import 'package:admin_moderation/src/features/case/domain/repositories/appeal_repository.dart'
    as _i69;
import 'package:admin_moderation/src/features/case/domain/repositories/automated_decision_repository.dart'
    as _i306;
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart'
    as _i889;
import 'package:admin_moderation/src/features/case/domain/repositories/event_review_repository.dart'
    as _i230;
import 'package:admin_moderation/src/features/case/domain/repositories/invitation_file_repository.dart'
    as _i60;
import 'package:admin_moderation/src/features/case/domain/repositories/police_report_repository.dart'
    as _i342;
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart'
    as _i933;
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart'
    as _i252;
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart'
    as _i4;
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart'
    as _i425;
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart'
    as _i959;
import 'package:admin_moderation/src/features/case/domain/usecases/get_event_review_use_case.dart'
    as _i16;
import 'package:admin_moderation/src/features/case/domain/usecases/get_invitation_file_use_case.dart'
    as _i131;
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart'
    as _i620;
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart'
    as _i501;
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart'
    as _i470;
import 'package:admin_moderation/src/features/case/domain/usecases/list_invitation_file_templates_use_case.dart'
    as _i251;
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart'
    as _i1009;
import 'package:admin_moderation/src/features/case/domain/usecases/record_police_report_use_case.dart'
    as _i603;
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart'
    as _i573;
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_age_check_use_case.dart'
    as _i541;
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_invitation_file_use_case.dart'
    as _i800;
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart'
    as _i245;
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart'
    as _i1048;
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart'
    as _i316;
import 'package:admin_moderation/src/features/case/presentation/blocs/automated_decisions/automated_decisions_bloc.dart'
    as _i490;
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart'
    as _i118;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart'
    as _i544;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart'
    as _i199;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart'
    as _i643;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart'
    as _i1039;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart'
    as _i239;
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart'
    as _i422;
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart'
    as _i639;
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file/invitation_file_bloc.dart'
    as _i460;
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_decision/invitation_file_decision_bloc.dart'
    as _i258;
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_templates/invitation_file_templates_bloc.dart'
    as _i647;
import 'package:admin_moderation/src/features/case/presentation/blocs/police_report/police_report_bloc.dart'
    as _i1068;
import 'package:admin_moderation/src/features/case/presentation/blocs/reply_templates/reply_templates_bloc.dart'
    as _i909;
import 'package:admin_moderation/src/features/queue/data/datasources/case_registration_remote_data_source.dart'
    as _i46;
import 'package:admin_moderation/src/features/queue/data/datasources/fake_case_registration_remote_data_source.dart'
    as _i392;
import 'package:admin_moderation/src/features/queue/data/datasources/fake_queue_remote_data_source.dart'
    as _i594;
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart'
    as _i928;
import 'package:admin_moderation/src/features/queue/data/repositories/case_registration_repository_impl.dart'
    as _i554;
import 'package:admin_moderation/src/features/queue/data/repositories/queue_repository_impl.dart'
    as _i63;
import 'package:admin_moderation/src/features/queue/domain/repositories/case_registration_repository.dart'
    as _i545;
import 'package:admin_moderation/src/features/queue/domain/repositories/queue_repository.dart'
    as _i798;
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart'
    as _i134;
import 'package:admin_moderation/src/features/queue/domain/usecases/register_case_use_case.dart'
    as _i940;
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart'
    as _i634;
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart'
    as _i214;
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/fake_staff_alert_remote_data_source.dart'
    as _i978;
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/staff_alert_remote_data_source.dart'
    as _i742;
import 'package:admin_moderation/src/features/staff_alerts/data/repositories/staff_alert_repository_impl.dart'
    as _i593;
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart'
    as _i502;
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/get_unread_staff_alert_count_use_case.dart'
    as _i334;
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/list_staff_alerts_use_case.dart'
    as _i561;
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/mark_staff_alert_read_use_case.dart'
    as _i1047;
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alert_read/staff_alert_read_bloc.dart'
    as _i665;
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts/staff_alerts_bloc.dart'
    as _i183;
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts_badge/staff_alerts_badge_bloc.dart'
    as _i523;
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/datasources/fake_staff_push_token_remote_data_source.dart'
    as _i491;
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/datasources/staff_push_token_remote_data_source.dart'
    as _i625;
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/repositories/staff_push_token_repository_impl.dart'
    as _i896;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart'
    as _i953;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart'
    as _i616;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/disable_staff_web_push_use_case.dart'
    as _i901;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/dismiss_staff_web_push_prompt_use_case.dart'
    as _i727;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/enable_staff_web_push_use_case.dart'
    as _i988;
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/set_up_staff_web_push_use_case.dart'
    as _i388;
import 'package:admin_moderation/src/features/staff_alerts/web_push/presentation/blocs/staff_web_push/staff_web_push_bloc.dart'
    as _i697;
import 'package:admin_moderation/src/features/stop_words/data/datasources/fake_stop_word_remote_data_source.dart'
    as _i128;
import 'package:admin_moderation/src/features/stop_words/data/datasources/stop_word_remote_data_source.dart'
    as _i611;
import 'package:admin_moderation/src/features/stop_words/data/repositories/stop_word_repository_impl.dart'
    as _i398;
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart'
    as _i902;
import 'package:admin_moderation/src/features/stop_words/domain/usecases/archive_stop_word_use_case.dart'
    as _i844;
import 'package:admin_moderation/src/features/stop_words/domain/usecases/create_stop_word_use_case.dart'
    as _i57;
import 'package:admin_moderation/src/features/stop_words/domain/usecases/list_stop_words_use_case.dart'
    as _i905;
import 'package:admin_moderation/src/features/stop_words/domain/usecases/update_stop_word_use_case.dart'
    as _i532;
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_archive/stop_word_archive_bloc.dart'
    as _i852;
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_create/stop_word_create_bloc.dart'
    as _i216;
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_update/stop_word_update_bloc.dart'
    as _i966;
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_words/stop_words_bloc.dart'
    as _i969;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _fake = 'fake';
const String _real = 'real';

class AdminModerationPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i140.FakeAppeals>(() => _i140.FakeAppeals());
    gh.lazySingleton<_i91.FakeCaseActions>(() => _i91.FakeCaseActions());
    gh.lazySingleton<_i694.FakeCaseAssignments>(
      () => _i694.FakeCaseAssignments(),
    );
    gh.lazySingleton<_i1018.FakeCaseReplies>(() => _i1018.FakeCaseReplies());
    gh.lazySingleton<_i759.FakeCaseTriage>(() => _i759.FakeCaseTriage());
    gh.lazySingleton<_i760.FakeEventReviews>(() => _i760.FakeEventReviews());
    gh.lazySingleton<_i878.FakeInvitationFiles>(
      () => _i878.FakeInvitationFiles(),
    );
    gh.lazySingleton<_i266.FakePoliceReports>(() => _i266.FakePoliceReports());
    gh.lazySingleton<_i494.FakeRegisteredCases>(
      () => _i494.FakeRegisteredCases(),
    );
    gh.singleton<_i928.QueueRemoteDataSource>(
      () => _i594.FakeQueueRemoteDataSource(
        gh<_i694.FakeCaseAssignments>(),
        gh<_i759.FakeCaseTriage>(),
        gh<_i1018.FakeCaseReplies>(),
        gh<_i760.FakeEventReviews>(),
        gh<_i140.FakeAppeals>(),
        gh<_i494.FakeRegisteredCases>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i727.DismissStaffWebPushPromptUseCase>(
      () => _i727.DismissStaffWebPushPromptUseCase(
        gh<_i953.StaffWebPushGateway>(),
      ),
    );
    gh.lazySingleton<_i625.StaffPushTokenRemoteDataSource>(
      () => _i491.FakeStaffPushTokenRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.singleton<_i327.AssignableStaffRemoteDataSource>(
      () => _i327.FakeAssignableStaffRemoteDataSource(),
    );
    gh.lazySingleton<_i566.AgeReviewRemoteDataSource>(
      () => _i977.FakeAgeReviewRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.singleton<_i611.StopWordRemoteDataSource>(
      () => _i128.FakeStopWordRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i742.StaffAlertRemoteDataSource>(
      () => _i978.FakeStaffAlertRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i742.StaffAlertRemoteDataSource>(
      () => _i742.StaffAlertRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i240.ActionRemoteDataSource>(
      () => _i240.ActionRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i210.CaseRemoteDataSource>(
      () => _i642.FakeCaseRemoteDataSource(
        gh<_i694.FakeCaseAssignments>(),
        gh<_i759.FakeCaseTriage>(),
        gh<_i91.FakeCaseActions>(),
        gh<_i1018.FakeCaseReplies>(),
        gh<_i760.FakeEventReviews>(),
        gh<_i140.FakeAppeals>(),
        gh<_i494.FakeRegisteredCases>(),
        gh<_i266.FakePoliceReports>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i619.EventReviewRemoteDataSource>(
      () => _i619.EventReviewRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i755.AutomatedDecisionRemoteDataSource>(
      () =>
          _i1058.FakeAutomatedDecisionRemoteDataSource(gh<_i140.FakeAppeals>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i410.InvitationFileRemoteDataSource>(
      () => _i410.InvitationFileRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i619.EventReviewRemoteDataSource>(
      () => _i179.FakeEventReviewRemoteDataSource(gh<_i760.FakeEventReviews>()),
      registerFor: {_fake},
    );
    gh.singleton<_i46.CaseRegistrationRemoteDataSource>(
      () => _i392.FakeCaseRegistrationRemoteDataSource(
        gh<_i494.FakeRegisteredCases>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i755.AutomatedDecisionRemoteDataSource>(
      () => _i755.AutomatedDecisionRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i355.AppealRemoteDataSource>(
      () => _i355.AppealRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i265.PoliceReportRemoteDataSource>(
      () => _i451.FakePoliceReportRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i266.FakePoliceReports>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i928.QueueRemoteDataSource>(
      () => _i928.QueueRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i265.PoliceReportRemoteDataSource>(
      () => _i265.PoliceReportRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i210.CaseRemoteDataSource>(
      () => _i210.CaseRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i213.AgeCheckRemoteDataSource>(
      () => _i213.AgeCheckRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i566.AgeReviewRemoteDataSource>(
      () => _i566.AgeReviewRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i967.ReplyRemoteDataSource>(
      () => _i967.ReplyRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i46.CaseRegistrationRemoteDataSource>(
      () => _i46.CaseRegistrationRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i611.StopWordRemoteDataSource>(
      () => _i611.StopWordRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i967.ReplyRemoteDataSource>(
      () => _i512.FakeReplyRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i1018.FakeCaseReplies>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i798.QueueRepository>(
      () => _i63.QueueRepositoryImpl(gh<_i928.QueueRemoteDataSource>()),
    );
    gh.lazySingleton<_i306.AutomatedDecisionRepository>(
      () => _i1038.AutomatedDecisionRepositoryImpl(
        gh<_i755.AutomatedDecisionRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i933.ReplyRepository>(
      () => _i624.ReplyRepositoryImpl(gh<_i967.ReplyRemoteDataSource>()),
    );
    gh.lazySingleton<_i501.ListAutomatedDecisionsUseCase>(
      () => _i501.ListAutomatedDecisionsUseCase(
        gh<_i306.AutomatedDecisionRepository>(),
      ),
    );
    gh.lazySingleton<_i706.AgeReviewRepository>(
      () =>
          _i106.AgeReviewRepositoryImpl(gh<_i566.AgeReviewRemoteDataSource>()),
    );
    gh.lazySingleton<_i616.StaffPushTokenRepository>(
      () => _i896.StaffPushTokenRepositoryImpl(
        gh<_i625.StaffPushTokenRemoteDataSource>(),
      ),
    );
    gh.singleton<_i355.AppealRemoteDataSource>(
      () => _i638.FakeAppealRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i140.FakeAppeals>(),
        gh<_i91.FakeCaseActions>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.singleton<_i240.ActionRemoteDataSource>(
      () => _i1008.FakeActionRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i91.FakeCaseActions>(),
        gh<_i760.FakeEventReviews>(),
        gh<_i140.FakeAppeals>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i901.DisableStaffWebPushUseCase>(
      () => _i901.DisableStaffWebPushUseCase(
        gh<_i953.StaffWebPushGateway>(),
        gh<_i616.StaffPushTokenRepository>(),
      ),
    );
    gh.lazySingleton<_i545.CaseRegistrationRepository>(
      () => _i554.CaseRegistrationRepositoryImpl(
        gh<_i46.CaseRegistrationRemoteDataSource>(),
      ),
    );
    gh.singleton<_i213.AgeCheckRemoteDataSource>(
      () => _i124.FakeAgeCheckRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i91.FakeCaseActions>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i988.EnableStaffWebPushUseCase>(
      () => _i988.EnableStaffWebPushUseCase(
        gh<_i953.StaffWebPushGateway>(),
        gh<_i616.StaffPushTokenRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i388.SetUpStaffWebPushUseCase>(
      () => _i388.SetUpStaffWebPushUseCase(
        gh<_i953.StaffWebPushGateway>(),
        gh<_i616.StaffPushTokenRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i620.ListAppealTemplatesUseCase>(
      () => _i620.ListAppealTemplatesUseCase(gh<_i933.ReplyRepository>()),
    );
    gh.lazySingleton<_i251.ListInvitationFileTemplatesUseCase>(
      () =>
          _i251.ListInvitationFileTemplatesUseCase(gh<_i933.ReplyRepository>()),
    );
    gh.lazySingleton<_i1009.ListReplyTemplatesUseCase>(
      () => _i1009.ListReplyTemplatesUseCase(gh<_i933.ReplyRepository>()),
    );
    gh.lazySingleton<_i889.CaseRepository>(
      () => _i1011.CaseRepositoryImpl(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i327.AssignableStaffRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i230.EventReviewRepository>(
      () => _i802.EventReviewRepositoryImpl(
        gh<_i619.EventReviewRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i4.AssignCaseUseCase>(
      () => _i4.AssignCaseUseCase(
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i959.GetCaseUseCase>(
      () => _i959.GetCaseUseCase(
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i245.TriageCaseUseCase>(
      () => _i245.TriageCaseUseCase(
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i502.StaffAlertRepository>(
      () => _i593.StaffAlertRepositoryImpl(
        gh<_i742.StaffAlertRemoteDataSource>(),
      ),
    );
    gh.singleton<_i410.InvitationFileRemoteDataSource>(
      () => _i70.FakeInvitationFileRemoteDataSource(
        gh<_i210.CaseRemoteDataSource>(),
        gh<_i878.FakeInvitationFiles>(),
        gh<_i1018.FakeCaseReplies>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i470.ListCasesUseCase>(
      () => _i470.ListCasesUseCase(gh<_i889.CaseRepository>()),
    );
    gh.lazySingleton<_i134.GetQueueUseCase>(
      () => _i134.GetQueueUseCase(
        gh<_i798.QueueRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i342.PoliceReportRepository>(
      () => _i945.PoliceReportRepositoryImpl(
        gh<_i265.PoliceReportRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i697.StaffWebPushBloc>(
      () => _i697.StaffWebPushBloc(
        gh<_i388.SetUpStaffWebPushUseCase>(),
        gh<_i988.EnableStaffWebPushUseCase>(),
        gh<_i727.DismissStaffWebPushPromptUseCase>(),
        gh<_i901.DisableStaffWebPushUseCase>(),
      ),
    );
    gh.factory<_i490.AutomatedDecisionsBloc>(
      () => _i490.AutomatedDecisionsBloc(
        gh<_i501.ListAutomatedDecisionsUseCase>(),
      ),
    );
    gh.lazySingleton<_i16.GetEventReviewUseCase>(
      () => _i16.GetEventReviewUseCase(gh<_i230.EventReviewRepository>()),
    );
    gh.factory<_i639.EventReviewBloc>(
      () => _i639.EventReviewBloc(gh<_i16.GetEventReviewUseCase>()),
    );
    gh.factory<_i647.InvitationFileTemplatesBloc>(
      () => _i647.InvitationFileTemplatesBloc(
        gh<_i251.ListInvitationFileTemplatesUseCase>(),
      ),
    );
    gh.factory<_i214.QueueBloc>(
      () => _i214.QueueBloc(gh<_i134.GetQueueUseCase>()),
    );
    gh.factory<_i316.AppealTemplatesBloc>(
      () => _i316.AppealTemplatesBloc(gh<_i620.ListAppealTemplatesUseCase>()),
    );
    gh.lazySingleton<_i69.AppealRepository>(
      () => _i657.AppealRepositoryImpl(gh<_i355.AppealRemoteDataSource>()),
    );
    gh.lazySingleton<_i334.GetUnreadStaffAlertCountUseCase>(
      () => _i334.GetUnreadStaffAlertCountUseCase(
        gh<_i502.StaffAlertRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i561.ListStaffAlertsUseCase>(
      () => _i561.ListStaffAlertsUseCase(
        gh<_i502.StaffAlertRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i1047.MarkStaffAlertReadUseCase>(
      () => _i1047.MarkStaffAlertReadUseCase(
        gh<_i502.StaffAlertRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i902.StopWordRepository>(
      () => _i398.StopWordRepositoryImpl(gh<_i611.StopWordRemoteDataSource>()),
    );
    gh.factory<_i118.CaseBloc>(
      () => _i118.CaseBloc(gh<_i959.GetCaseUseCase>()),
    );
    gh.lazySingleton<_i940.RegisterCaseUseCase>(
      () => _i940.RegisterCaseUseCase(
        gh<_i545.CaseRegistrationRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i157.ActionRepository>(
      () => _i585.ActionRepositoryImpl(gh<_i240.ActionRemoteDataSource>()),
    );
    gh.lazySingleton<_i556.DecideAgeReviewUseCase>(
      () => _i556.DecideAgeReviewUseCase(
        gh<_i706.AgeReviewRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i36.ListAgeReviewsUseCase>(
      () => _i36.ListAgeReviewsUseCase(
        gh<_i706.AgeReviewRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i573.ReplyToCaseUseCase>(
      () => _i573.ReplyToCaseUseCase(
        gh<_i933.ReplyRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i643.CaseAssignmentBloc>(
      () => _i643.CaseAssignmentBloc(gh<_i4.AssignCaseUseCase>()),
    );
    gh.factory<_i523.StaffAlertsBadgeBloc>(
      () => _i523.StaffAlertsBadgeBloc(
        gh<_i334.GetUnreadStaffAlertCountUseCase>(),
      ),
    );
    gh.lazySingleton<_i603.RecordPoliceReportUseCase>(
      () => _i603.RecordPoliceReportUseCase(
        gh<_i342.PoliceReportRepository>(),
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i586.AgeCheckRepository>(
      () => _i886.AgeCheckRepositoryImpl(gh<_i213.AgeCheckRemoteDataSource>()),
    );
    gh.lazySingleton<_i60.InvitationFileRepository>(
      () => _i784.InvitationFileRepositoryImpl(
        gh<_i410.InvitationFileRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i252.ApplyActionUseCase>(
      () => _i252.ApplyActionUseCase(
        gh<_i157.ActionRepository>(),
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i909.ReplyTemplatesBloc>(
      () => _i909.ReplyTemplatesBloc(gh<_i1009.ListReplyTemplatesUseCase>()),
    );
    gh.factory<_i56.AgeReviewDecisionBloc>(
      () => _i56.AgeReviewDecisionBloc(gh<_i556.DecideAgeReviewUseCase>()),
    );
    gh.factory<_i1039.CaseListBloc>(
      () => _i1039.CaseListBloc(gh<_i470.ListCasesUseCase>()),
    );
    gh.factory<_i422.CaseTriageBloc>(
      () => _i422.CaseTriageBloc(gh<_i245.TriageCaseUseCase>()),
    );
    gh.factory<_i1068.PoliceReportBloc>(
      () => _i1068.PoliceReportBloc(gh<_i603.RecordPoliceReportUseCase>()),
    );
    gh.factory<_i183.StaffAlertsBloc>(
      () => _i183.StaffAlertsBloc(gh<_i561.ListStaffAlertsUseCase>()),
    );
    gh.factory<_i665.StaffAlertReadBloc>(
      () => _i665.StaffAlertReadBloc(gh<_i1047.MarkStaffAlertReadUseCase>()),
    );
    gh.factory<_i196.AgeReviewsBloc>(
      () => _i196.AgeReviewsBloc(gh<_i36.ListAgeReviewsUseCase>()),
    );
    gh.factory<_i634.CaseRegistrationBloc>(
      () => _i634.CaseRegistrationBloc(gh<_i940.RegisterCaseUseCase>()),
    );
    gh.factory<_i544.CaseActionBloc>(
      () => _i544.CaseActionBloc(gh<_i252.ApplyActionUseCase>()),
    );
    gh.lazySingleton<_i425.DecideAppealUseCase>(
      () => _i425.DecideAppealUseCase(
        gh<_i69.AppealRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i844.ArchiveStopWordUseCase>(
      () => _i844.ArchiveStopWordUseCase(
        gh<_i902.StopWordRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i57.CreateStopWordUseCase>(
      () => _i57.CreateStopWordUseCase(
        gh<_i902.StopWordRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i905.ListStopWordsUseCase>(
      () => _i905.ListStopWordsUseCase(
        gh<_i902.StopWordRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i532.UpdateStopWordUseCase>(
      () => _i532.UpdateStopWordUseCase(
        gh<_i902.StopWordRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i239.CaseReplyBloc>(
      () => _i239.CaseReplyBloc(gh<_i573.ReplyToCaseUseCase>()),
    );
    gh.factory<_i966.StopWordUpdateBloc>(
      () => _i966.StopWordUpdateBloc(gh<_i532.UpdateStopWordUseCase>()),
    );
    gh.factory<_i1048.AppealDecisionBloc>(
      () => _i1048.AppealDecisionBloc(gh<_i425.DecideAppealUseCase>()),
    );
    gh.lazySingleton<_i131.GetInvitationFileUseCase>(
      () => _i131.GetInvitationFileUseCase(
        gh<_i60.InvitationFileRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i800.ResolveInvitationFileUseCase>(
      () => _i800.ResolveInvitationFileUseCase(
        gh<_i60.InvitationFileRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i216.StopWordCreateBloc>(
      () => _i216.StopWordCreateBloc(gh<_i57.CreateStopWordUseCase>()),
    );
    gh.lazySingleton<_i541.ResolveAgeCheckUseCase>(
      () => _i541.ResolveAgeCheckUseCase(
        gh<_i586.AgeCheckRepository>(),
        gh<_i889.CaseRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i852.StopWordArchiveBloc>(
      () => _i852.StopWordArchiveBloc(gh<_i844.ArchiveStopWordUseCase>()),
    );
    gh.factory<_i969.StopWordsBloc>(
      () => _i969.StopWordsBloc(gh<_i905.ListStopWordsUseCase>()),
    );
    gh.factory<_i199.CaseAgeCheckBloc>(
      () => _i199.CaseAgeCheckBloc(gh<_i541.ResolveAgeCheckUseCase>()),
    );
    gh.factory<_i258.InvitationFileDecisionBloc>(
      () => _i258.InvitationFileDecisionBloc(
        gh<_i800.ResolveInvitationFileUseCase>(),
      ),
    );
    gh.factory<_i460.InvitationFileBloc>(
      () => _i460.InvitationFileBloc(gh<_i131.GetInvitationFileUseCase>()),
    );
  }
}
