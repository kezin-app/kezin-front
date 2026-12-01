// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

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
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart'
    as _i369;
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart'
    as _i514;
import 'package:admin_compliance/src/features/incidents/domain/usecases/register_incident_use_case.dart'
    as _i845;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart'
    as _i1041;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart'
    as _i159;
import 'package:admin_compliance/src/features/incidents/presentation/blocs/register_incident/register_incident_bloc.dart'
    as _i234;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

class AdminCompliancePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i451.GetComplianceEntriesUseCase>(() =>
        _i451.GetComplianceEntriesUseCase(
            gh<_i191.AdminStaffSessionContract>()));
    gh.factory<_i589.ComplianceHomeBloc>(() =>
        _i589.ComplianceHomeBloc(gh<_i451.GetComplianceEntriesUseCase>()));
    gh.lazySingleton<_i932.AccessLogRemoteDataSource>(() =>
        _i743.FakeAccessLogRemoteDataSource(
            gh<_i191.AdminStaffSessionContract>()));
    gh.lazySingleton<_i873.IncidentRemoteDataSource>(() =>
        _i183.FakeIncidentRemoteDataSource(
            gh<_i191.AdminStaffSessionContract>()));
    gh.lazySingleton<_i1023.ActionLogRemoteDataSource>(() =>
        _i360.FakeActionLogRemoteDataSource(
            gh<_i191.AdminStaffSessionContract>()));
    gh.lazySingleton<_i905.AccessLogRepository>(() =>
        _i855.AccessLogRepositoryImpl(gh<_i932.AccessLogRemoteDataSource>()));
    gh.lazySingleton<_i343.ListAccessLogUseCase>(
        () => _i343.ListAccessLogUseCase(
              gh<_i905.AccessLogRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i652.AccessLogBloc>(
        () => _i652.AccessLogBloc(gh<_i343.ListAccessLogUseCase>()));
    gh.lazySingleton<_i432.ActionLogRepository>(() =>
        _i463.ActionLogRepositoryImpl(gh<_i1023.ActionLogRemoteDataSource>()));
    gh.lazySingleton<_i470.IncidentRepository>(() =>
        _i182.IncidentRepositoryImpl(gh<_i873.IncidentRemoteDataSource>()));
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
    gh.factory<_i752.ActionLogBloc>(
        () => _i752.ActionLogBloc(gh<_i874.ListActionLogUseCase>()));
    gh.lazySingleton<_i369.GetIncidentUseCase>(() => _i369.GetIncidentUseCase(
          gh<_i470.IncidentRepository>(),
          gh<_i191.AdminStaffSessionContract>(),
        ));
    gh.lazySingleton<_i514.ListIncidentsUseCase>(
        () => _i514.ListIncidentsUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.lazySingleton<_i845.RegisterIncidentUseCase>(
        () => _i845.RegisterIncidentUseCase(
              gh<_i470.IncidentRepository>(),
              gh<_i191.AdminStaffSessionContract>(),
            ));
    gh.factory<_i234.RegisterIncidentBloc>(
        () => _i234.RegisterIncidentBloc(gh<_i845.RegisterIncidentUseCase>()));
    gh.factory<_i742.ActionLogEntryBloc>(
        () => _i742.ActionLogEntryBloc(gh<_i109.GetActionLogEntryUseCase>()));
    gh.factory<_i1041.IncidentBloc>(
        () => _i1041.IncidentBloc(gh<_i369.GetIncidentUseCase>()));
    gh.factory<_i159.IncidentListBloc>(
        () => _i159.IncidentListBloc(gh<_i514.ListIncidentsUseCase>()));
  }
}
