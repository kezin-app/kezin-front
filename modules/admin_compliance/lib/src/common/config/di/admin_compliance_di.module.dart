// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_compliance/src/features/access_log/data/datasources/access_log_remote_data_source.dart'
    as _i932;
import 'package:admin_compliance/src/features/access_log/data/datasources/fake_access_log_remote_data_source.dart'
    as _i743;
import 'package:admin_compliance/src/features/access_log/data/repositories/access_log_repository_impl.dart'
    as _i855;
import 'package:admin_compliance/src/features/access_log/domain/repositories/access_log_repository.dart'
    as _i905;
import 'package:admin_compliance/src/features/access_log/domain/usecases/list_access_log_use_case.dart'
    as _i343;
import 'package:admin_compliance/src/features/access_log/presentation/blocs/access_log/access_log_bloc.dart'
    as _i652;
import 'package:admin_compliance/src/features/action_log/data/datasources/action_log_remote_data_source.dart'
    as _i1023;
import 'package:admin_compliance/src/features/action_log/data/datasources/fake_action_log_remote_data_source.dart'
    as _i360;
import 'package:admin_compliance/src/features/action_log/data/repositories/action_log_repository_impl.dart'
    as _i463;
import 'package:admin_compliance/src/features/action_log/domain/repositories/action_log_repository.dart'
    as _i432;
import 'package:admin_compliance/src/features/action_log/domain/usecases/get_action_log_entry_use_case.dart'
    as _i109;
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart'
    as _i874;
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log/action_log_bloc.dart'
    as _i752;
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log_entry/action_log_entry_bloc.dart'
    as _i742;
import 'package:admin_compliance/src/features/app_config/data/datasources/app_config_remote_data_source.dart'
    as _i938;
import 'package:admin_compliance/src/features/app_config/data/datasources/fake_app_config_remote_data_source.dart'
    as _i720;
import 'package:admin_compliance/src/features/app_config/data/repositories/app_config_repository_impl.dart'
    as _i680;
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart'
    as _i246;
import 'package:admin_compliance/src/features/app_config/domain/usecases/get_map_config_use_case.dart'
    as _i728;
import 'package:admin_compliance/src/features/app_config/domain/usecases/list_app_versions_use_case.dart'
    as _i286;
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_app_version_use_case.dart'
    as _i851;
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_map_config_use_case.dart'
    as _i816;
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/app_version_save_bloc.dart'
    as _i942;
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/map_config_save_bloc.dart'
    as _i81;
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart'
    as _i577;
import 'package:admin_compliance/src/features/app_config/presentation/blocs/map_config/map_config_bloc.dart'
    as _i396;
import 'package:admin_compliance/src/features/home/domain/usecases/get_compliance_entries_use_case.dart'
    as _i451;
import 'package:admin_compliance/src/features/home/presentation/blocs/compliance_home/compliance_home_bloc.dart'
    as _i589;
import 'package:admin_compliance/src/features/incidents/data/datasources/fake_incident_remote_data_source.dart'
    as _i183;
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart'
    as _i873;
import 'package:admin_compliance/src/features/incidents/data/repositories/incident_repository_impl.dart'
    as _i182;
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart'
    as _i470;
import 'package:admin_compliance/src/features/incidents/domain/usecases/close_incident_use_case.dart'
    as _i132;
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_authority_notice_use_case.dart'
    as _i820;
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart'
    as _i369;
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart'
    as _i514;
import 'package:admin_compliance/src/features/incidents/domain/usecases/notify_incident_users_use_case.dart'
    as _i783;
import 'package:admin_compliance/src/features/incidents/domain/usecases/record_incident_step_use_case.dart'
    as _i660;
import 'package:admin_compliance/src/features/incidents/domain/usecases/register_incident_use_case.dart'
    as _i845;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/authority_notice/authority_notice_bloc.dart'
    as _i759;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/close_incident/close_incident_bloc.dart'
    as _i508;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart'
    as _i1041;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart'
    as _i159;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/notify_users/notify_users_bloc.dart'
    as _i165;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/record_step/record_step_bloc.dart'
    as _i986;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/register_incident/register_incident_bloc.dart'
    as _i234;
import 'package:admin_compliance/src/features/legal_documents/data/datasources/fake_legal_document_remote_data_source.dart'
    as _i136;
import 'package:admin_compliance/src/features/legal_documents/data/datasources/legal_document_remote_data_source.dart'
    as _i67;
import 'package:admin_compliance/src/features/legal_documents/data/repositories/legal_document_repository_impl.dart'
    as _i36;
import 'package:admin_compliance/src/features/legal_documents/domain/repositories/legal_document_repository.dart'
    as _i626;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/announce_legal_version_use_case.dart'
    as _i281;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/create_legal_version_use_case.dart'
    as _i821;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/get_legal_version_use_case.dart'
    as _i903;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/list_legal_versions_use_case.dart'
    as _i245;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/publish_legal_version_use_case.dart'
    as _i306;
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/update_legal_text_use_case.dart'
    as _i305;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version/legal_version_bloc.dart'
    as _i395;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_announce_bloc.dart'
    as _i999;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_publish_bloc.dart'
    as _i255;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_text_save_bloc.dart'
    as _i1026;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_version_create_bloc.dart'
    as _i247;
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_versions/legal_versions_bloc.dart'
    as _i465;
import 'package:admin_compliance/src/features/server_config/data/datasources/fake_server_config_remote_data_source.dart'
    as _i285;
import 'package:admin_compliance/src/features/server_config/data/datasources/server_config_remote_data_source.dart'
    as _i786;
import 'package:admin_compliance/src/features/server_config/data/repositories/server_config_repository_impl.dart'
    as _i133;
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart'
    as _i1042;
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_calendar_days_use_case.dart'
    as _i756;
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_parameters_use_case.dart'
    as _i276;
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_calendar_day_use_case.dart'
    as _i101;
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_parameter_use_case.dart'
    as _i1013;
import 'package:admin_compliance/src/features/server_config/presentation/blocs/calendar/calendar_bloc.dart'
    as _i832;
import 'package:admin_compliance/src/features/server_config/presentation/blocs/parameters/parameters_bloc.dart'
    as _i473;
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/calendar_day_save_bloc.dart'
    as _i868;
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/parameter_save_bloc.dart'
    as _i1024;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _fake = 'fake';
const String _real = 'real';

class AdminCompliancePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i932.AccessLogRemoteDataSource>(
      () => _i743.FakeAccessLogRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i786.ServerConfigRemoteDataSource>(
      () => _i285.FakeServerConfigRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i873.IncidentRemoteDataSource>(
      () => _i183.FakeIncidentRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i938.AppConfigRemoteDataSource>(
      () => _i720.FakeAppConfigRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i1023.ActionLogRemoteDataSource>(
      () => _i360.FakeActionLogRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i67.LegalDocumentRemoteDataSource>(
      () => _i136.FakeLegalDocumentRemoteDataSource(
          gh<_i191.AdminStaffSessionContract>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i786.ServerConfigRemoteDataSource>(
      () => _i786.ServerConfigRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i1042.ServerConfigRepository>(() =>
        _i133.ServerConfigRepositoryImpl(
            gh<_i786.ServerConfigRemoteDataSource>()));
    gh.lazySingleton<_i932.AccessLogRemoteDataSource>(
      () => _i932.AccessLogRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i67.LegalDocumentRemoteDataSource>(
      () => _i67.LegalDocumentRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i1023.ActionLogRemoteDataSource>(
      () => _i1023.ActionLogRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i873.IncidentRemoteDataSource>(
      () => _i873.IncidentRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i938.AppConfigRemoteDataSource>(
      () => _i938.AppConfigRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i451.GetComplianceEntriesUseCase>(() =>
        _i451.GetComplianceEntriesUseCase(
            gh<_i191.AdminStaffSessionContract>()));
    gh.lazySingleton<_i905.AccessLogRepository>(() =>
        _i855.AccessLogRepositoryImpl(gh<_i932.AccessLogRemoteDataSource>()));
    gh.lazySingleton<_i626.LegalDocumentRepository>(() =>
        _i36.LegalDocumentRepositoryImpl(
            gh<_i67.LegalDocumentRemoteDataSource>()));
    gh.lazySingleton<_i756.ListCalendarDaysUseCase>(
        () => _i756.ListCalendarDaysUseCase(
              gh<_i1042.ServerConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i276.ListParametersUseCase>(
        () => _i276.ListParametersUseCase(
              gh<_i1042.ServerConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i101.UpdateCalendarDayUseCase>(
        () => _i101.UpdateCalendarDayUseCase(
              gh<_i1042.ServerConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i1013.UpdateParameterUseCase>(
        () => _i1013.UpdateParameterUseCase(
              gh<_i1042.ServerConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i589.ComplianceHomeBloc>(() =>
        _i589.ComplianceHomeBloc(gh<_i451.GetComplianceEntriesUseCase>()));
    gh.factory<_i868.CalendarDaySaveBloc>(
        () => _i868.CalendarDaySaveBloc(gh<_i101.UpdateCalendarDayUseCase>()));
    gh.lazySingleton<_i432.ActionLogRepository>(() =>
        _i463.ActionLogRepositoryImpl(gh<_i1023.ActionLogRemoteDataSource>()));
    gh.lazySingleton<_i281.AnnounceLegalVersionUseCase>(
        () => _i281.AnnounceLegalVersionUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i821.CreateLegalVersionUseCase>(
        () => _i821.CreateLegalVersionUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i903.GetLegalVersionUseCase>(
        () => _i903.GetLegalVersionUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i245.ListLegalVersionsUseCase>(
        () => _i245.ListLegalVersionsUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i306.PublishLegalVersionUseCase>(
        () => _i306.PublishLegalVersionUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i305.UpdateLegalTextUseCase>(
        () => _i305.UpdateLegalTextUseCase(
              gh<_i626.LegalDocumentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i832.CalendarBloc>(
        () => _i832.CalendarBloc(gh<_i756.ListCalendarDaysUseCase>()));
    gh.factory<_i465.LegalVersionsBloc>(
        () => _i465.LegalVersionsBloc(gh<_i245.ListLegalVersionsUseCase>()));
    gh.factory<_i473.ParametersBloc>(
        () => _i473.ParametersBloc(gh<_i276.ListParametersUseCase>()));
    gh.factory<_i1026.LegalTextSaveBloc>(
        () => _i1026.LegalTextSaveBloc(gh<_i305.UpdateLegalTextUseCase>()));
    gh.factory<_i999.LegalAnnounceBloc>(
        () => _i999.LegalAnnounceBloc(gh<_i281.AnnounceLegalVersionUseCase>()));
    gh.lazySingleton<_i470.IncidentRepository>(() =>
        _i182.IncidentRepositoryImpl(gh<_i873.IncidentRemoteDataSource>()));
    gh.lazySingleton<_i246.AppConfigRepository>(() =>
        _i680.AppConfigRepositoryImpl(gh<_i938.AppConfigRemoteDataSource>()));
    gh.lazySingleton<_i343.ListAccessLogUseCase>(
        () => _i343.ListAccessLogUseCase(
              gh<_i905.AccessLogRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i395.LegalVersionBloc>(
        () => _i395.LegalVersionBloc(gh<_i903.GetLegalVersionUseCase>()));
    gh.factory<_i1024.ParameterSaveBloc>(
        () => _i1024.ParameterSaveBloc(gh<_i1013.UpdateParameterUseCase>()));
    gh.lazySingleton<_i728.GetMapConfigUseCase>(() => _i728.GetMapConfigUseCase(
          gh<_i246.AppConfigRepository>(),
          gh<_i191.AdminStaffSessionContract>(),
        ));
    gh.lazySingleton<_i286.ListAppVersionsUseCase>(
        () => _i286.ListAppVersionsUseCase(
              gh<_i246.AppConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i851.UpdateAppVersionUseCase>(
        () => _i851.UpdateAppVersionUseCase(
              gh<_i246.AppConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i816.UpdateMapConfigUseCase>(
        () => _i816.UpdateMapConfigUseCase(
              gh<_i246.AppConfigRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i652.AccessLogBloc>(
        () => _i652.AccessLogBloc(gh<_i343.ListAccessLogUseCase>()));
    gh.lazySingleton<_i132.CloseIncidentUseCase>(
        () => _i132.CloseIncidentUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i820.GetAuthorityNoticeUseCase>(
        () => _i820.GetAuthorityNoticeUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i369.GetIncidentUseCase>(() => _i369.GetIncidentUseCase(
          gh<_i470.IncidentRepository>(),
          gh<_i191.AdminStaffSessionContract>(),
        ));
    gh.lazySingleton<_i514.ListIncidentsUseCase>(
        () => _i514.ListIncidentsUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i783.NotifyIncidentUsersUseCase>(
        () => _i783.NotifyIncidentUsersUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i660.RecordIncidentStepUseCase>(
        () => _i660.RecordIncidentStepUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i845.RegisterIncidentUseCase>(
        () => _i845.RegisterIncidentUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i109.GetActionLogEntryUseCase>(
        () => _i109.GetActionLogEntryUseCase(
              gh<_i432.ActionLogRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i874.ListActionLogUseCase>(
        () => _i874.ListActionLogUseCase(
              gh<_i432.ActionLogRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i255.LegalPublishBloc>(
        () => _i255.LegalPublishBloc(gh<_i306.PublishLegalVersionUseCase>()));
    gh.factory<_i742.ActionLogEntryBloc>(
        () => _i742.ActionLogEntryBloc(gh<_i109.GetActionLogEntryUseCase>()));
    gh.factory<_i247.LegalVersionCreateBloc>(() =>
        _i247.LegalVersionCreateBloc(gh<_i821.CreateLegalVersionUseCase>()));
    gh.factory<_i1041.IncidentBloc>(
        () => _i1041.IncidentBloc(gh<_i369.GetIncidentUseCase>()));
    gh.factory<_i81.MapConfigSaveBloc>(
        () => _i81.MapConfigSaveBloc(gh<_i816.UpdateMapConfigUseCase>()));
    gh.factory<_i759.AuthorityNoticeBloc>(
        () => _i759.AuthorityNoticeBloc(gh<_i820.GetAuthorityNoticeUseCase>()));
    gh.factory<_i986.RecordStepBloc>(
        () => _i986.RecordStepBloc(gh<_i660.RecordIncidentStepUseCase>()));
    gh.factory<_i942.AppVersionSaveBloc>(
        () => _i942.AppVersionSaveBloc(gh<_i851.UpdateAppVersionUseCase>()));
    gh.factory<_i396.MapConfigBloc>(
        () => _i396.MapConfigBloc(gh<_i728.GetMapConfigUseCase>()));
    gh.factory<_i165.NotifyUsersBloc>(
        () => _i165.NotifyUsersBloc(gh<_i783.NotifyIncidentUsersUseCase>()));
    gh.factory<_i577.AppVersionsBloc>(
        () => _i577.AppVersionsBloc(gh<_i286.ListAppVersionsUseCase>()));
    gh.factory<_i159.IncidentListBloc>(
        () => _i159.IncidentListBloc(gh<_i514.ListIncidentsUseCase>()));
    gh.factory<_i752.ActionLogBloc>(
        () => _i752.ActionLogBloc(gh<_i874.ListActionLogUseCase>()));
    gh.factory<_i508.CloseIncidentBloc>(
        () => _i508.CloseIncidentBloc(gh<_i132.CloseIncidentUseCase>()));
    gh.factory<_i234.RegisterIncidentBloc>(
        () => _i234.RegisterIncidentBloc(gh<_i845.RegisterIncidentUseCase>()));
  }
}
