// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_safety/src/common/blocking/domain/repositories/user_blocker.dart'
    as _i491;
import 'package:client_safety/src/common/evidence/data/api/kezin_evidence_media_api.dart'
    as _i924;
import 'package:client_safety/src/common/evidence/data/datasources/evidence_remote_data_source.dart'
    as _i796;
import 'package:client_safety/src/common/evidence/data/di/evidence_api_module.dart'
    as _i267;
import 'package:client_safety/src/common/evidence/data/repositories/evidence_repository_impl.dart'
    as _i808;
import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart'
    as _i268;
import 'package:client_safety/src/features/blocks/data/api/kezin_blocks_api.dart'
    as _i397;
import 'package:client_safety/src/features/blocks/data/datasources/blocks_remote_data_source.dart'
    as _i10;
import 'package:client_safety/src/features/blocks/data/di/blocks_api_module.dart'
    as _i835;
import 'package:client_safety/src/features/blocks/data/repositories/blocks_repository_impl.dart'
    as _i692;
import 'package:client_safety/src/features/blocks/data/repositories/user_blocker_impl.dart'
    as _i482;
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart'
    as _i581;
import 'package:client_safety/src/features/blocks/domain/usecases/block_user_use_case.dart'
    as _i995;
import 'package:client_safety/src/features/blocks/domain/usecases/list_blocked_users_use_case.dart'
    as _i1054;
import 'package:client_safety/src/features/blocks/domain/usecases/unblock_user_use_case.dart'
    as _i751;
import 'package:client_safety/src/features/blocks/presentation/blocs/block_confirmation/block_confirmation_bloc.dart'
    as _i110;
import 'package:client_safety/src/features/blocks/presentation/blocs/blocked_users/blocked_users_bloc.dart'
    as _i362;
import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as _i894;
import 'package:client_safety/src/features/reports/data/datasources/guest_complaints_remote_data_source.dart'
    as _i923;
import 'package:client_safety/src/features/reports/data/datasources/reports_remote_data_source.dart'
    as _i1070;
import 'package:client_safety/src/features/reports/data/di/guest_reports_api_module.dart'
    as _i644;
import 'package:client_safety/src/features/reports/data/di/reports_api_module.dart'
    as _i656;
import 'package:client_safety/src/features/reports/data/repositories/guest_complaints_repository_impl.dart'
    as _i504;
import 'package:client_safety/src/features/reports/data/repositories/local_pending_reports_store.dart'
    as _i1038;
import 'package:client_safety/src/features/reports/data/repositories/reports_repository_impl.dart'
    as _i600;
import 'package:client_safety/src/features/reports/data/services/image_picker_evidence_picker.dart'
    as _i544;
import 'package:client_safety/src/features/reports/domain/entities/appeal_target.dart'
    as _i726;
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart'
    as _i168;
import 'package:client_safety/src/features/reports/domain/repositories/evidence_picker.dart'
    as _i163;
import 'package:client_safety/src/features/reports/domain/repositories/guest_complaints_repository.dart'
    as _i1029;
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart'
    as _i892;
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart'
    as _i26;
import 'package:client_safety/src/features/reports/domain/usecases/create_appeal_use_case.dart'
    as _i226;
import 'package:client_safety/src/features/reports/domain/usecases/flush_pending_reports_use_case.dart'
    as _i595;
import 'package:client_safety/src/features/reports/domain/usecases/get_automated_decision_use_case.dart'
    as _i539;
import 'package:client_safety/src/features/reports/domain/usecases/get_moderation_decision_use_case.dart'
    as _i891;
import 'package:client_safety/src/features/reports/domain/usecases/get_report_case_use_case.dart'
    as _i347;
import 'package:client_safety/src/features/reports/domain/usecases/list_guest_complaint_categories_use_case.dart'
    as _i438;
import 'package:client_safety/src/features/reports/domain/usecases/list_report_categories_use_case.dart'
    as _i716;
import 'package:client_safety/src/features/reports/domain/usecases/pick_evidence_use_case.dart'
    as _i965;
import 'package:client_safety/src/features/reports/domain/usecases/submit_guest_complaint_use_case.dart'
    as _i312;
import 'package:client_safety/src/features/reports/domain/usecases/submit_report_use_case.dart'
    as _i58;
import 'package:client_safety/src/features/reports/presentation/blocs/appeal_form/appeal_form_bloc.dart'
    as _i126;
import 'package:client_safety/src/features/reports/presentation/blocs/automated_decision/automated_decision_bloc.dart'
    as _i91;
import 'package:client_safety/src/features/reports/presentation/blocs/guest_complaint/guest_complaint_bloc.dart'
    as _i499;
import 'package:client_safety/src/features/reports/presentation/blocs/moderation_decision/moderation_decision_bloc.dart'
    as _i304;
import 'package:client_safety/src/features/reports/presentation/blocs/report_case/report_case_bloc.dart'
    as _i745;
import 'package:client_safety/src/features/reports/presentation/blocs/report_form/report_form_bloc.dart'
    as _i828;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;

class ClientSafetyPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final guestReportsApiModule = _$GuestReportsApiModule();
    final evidenceApiModule = _$EvidenceApiModule();
    final blocksApiModule = _$BlocksApiModule();
    final reportsApiModule = _$ReportsApiModule();
    gh.singleton<_i892.PendingReportsStore>(
      () => _i1038.LocalPendingReportsStore(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i163.EvidencePicker>(
      () => const _i544.ImagePickerEvidencePicker(),
    );
    gh.lazySingleton<_i894.KezinReportsApi>(
      () => guestReportsApiModule.guestReportsApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
      instanceName: 'guestReportsApi',
    );
    gh.lazySingleton<_i924.KezinEvidenceMediaApi>(
      () => evidenceApiModule.evidenceMediaApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i397.KezinBlocksApi>(
      () => blocksApiModule.blocksApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i894.KezinReportsApi>(
      () => reportsApiModule.reportsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i1070.ReportsRemoteDataSource>(
      () => _i1070.ReportsRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
        gh<_i894.KezinReportsApi>(),
      ),
    );
    gh.lazySingleton<_i965.PickEvidenceUseCase>(
      () => _i965.PickEvidenceUseCase(gh<_i163.EvidencePicker>()),
    );
    gh.singleton<_i26.ReportsRepository>(
      () => _i600.ReportsRepositoryImpl(gh<_i1070.ReportsRemoteDataSource>()),
    );
    gh.singleton<_i923.GuestComplaintsRemoteDataSource>(
      () => _i923.GuestComplaintsRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
        gh<_i894.KezinReportsApi>(instanceName: 'guestReportsApi'),
      ),
    );
    gh.singleton<_i796.EvidenceRemoteDataSource>(
      () =>
          _i796.EvidenceRemoteDataSourceImpl(gh<_i924.KezinEvidenceMediaApi>()),
    );
    gh.singleton<_i1029.GuestComplaintsRepository>(
      () => _i504.GuestComplaintsRepositoryImpl(
        gh<_i923.GuestComplaintsRemoteDataSource>(),
      ),
    );
    gh.singleton<_i10.BlocksRemoteDataSource>(
      () => _i10.BlocksRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
        gh<_i397.KezinBlocksApi>(),
      ),
    );
    gh.lazySingleton<_i539.GetAutomatedDecisionUseCase>(
      () => _i539.GetAutomatedDecisionUseCase(gh<_i26.ReportsRepository>()),
    );
    gh.lazySingleton<_i891.GetModerationDecisionUseCase>(
      () => _i891.GetModerationDecisionUseCase(gh<_i26.ReportsRepository>()),
    );
    gh.lazySingleton<_i347.GetReportCaseUseCase>(
      () => _i347.GetReportCaseUseCase(gh<_i26.ReportsRepository>()),
    );
    gh.lazySingleton<_i716.ListReportCategoriesUseCase>(
      () => _i716.ListReportCategoriesUseCase(gh<_i26.ReportsRepository>()),
    );
    gh.factoryParam<_i91.AutomatedDecisionBloc, String, dynamic>(
      (
        decisionId,
        _,
      ) => _i91.AutomatedDecisionBloc(
        decisionId,
        gh<_i539.GetAutomatedDecisionUseCase>(),
      ),
    );
    gh.factoryParam<_i304.ModerationDecisionBloc, String, dynamic>(
      (
        decisionId,
        _,
      ) => _i304.ModerationDecisionBloc(
        decisionId,
        gh<_i891.GetModerationDecisionUseCase>(),
      ),
    );
    gh.factoryParam<_i745.ReportCaseBloc, String, dynamic>(
      (
        caseId,
        _,
      ) => _i745.ReportCaseBloc(
        caseId,
        gh<_i347.GetReportCaseUseCase>(),
      ),
    );
    gh.singleton<_i581.BlocksRepository>(
      () => _i692.BlocksRepositoryImpl(gh<_i10.BlocksRemoteDataSource>()),
    );
    gh.singleton<_i268.EvidenceRepository>(
      () => _i808.EvidenceRepositoryImpl(gh<_i796.EvidenceRemoteDataSource>()),
    );
    gh.lazySingleton<_i438.ListGuestComplaintCategoriesUseCase>(
      () => _i438.ListGuestComplaintCategoriesUseCase(
        gh<_i1029.GuestComplaintsRepository>(),
      ),
    );
    gh.lazySingleton<_i312.SubmitGuestComplaintUseCase>(
      () => _i312.SubmitGuestComplaintUseCase(
        gh<_i1029.GuestComplaintsRepository>(),
      ),
    );
    gh.lazySingleton<_i226.CreateAppealUseCase>(
      () => _i226.CreateAppealUseCase(
        gh<_i26.ReportsRepository>(),
        gh<_i268.EvidenceRepository>(),
      ),
    );
    gh.lazySingleton<_i995.BlockUserUseCase>(
      () => _i995.BlockUserUseCase(gh<_i581.BlocksRepository>()),
    );
    gh.lazySingleton<_i1054.ListBlockedUsersUseCase>(
      () => _i1054.ListBlockedUsersUseCase(gh<_i581.BlocksRepository>()),
    );
    gh.lazySingleton<_i751.UnblockUserUseCase>(
      () => _i751.UnblockUserUseCase(gh<_i581.BlocksRepository>()),
    );
    gh.factoryParam<_i499.GuestComplaintBloc, _i168.ReportTarget, dynamic>(
      (
        target,
        _,
      ) => _i499.GuestComplaintBloc(
        target,
        gh<_i438.ListGuestComplaintCategoriesUseCase>(),
        gh<_i312.SubmitGuestComplaintUseCase>(),
      ),
    );
    gh.singleton<_i491.UserBlocker>(
      () => _i482.UserBlockerImpl(gh<_i581.BlocksRepository>()),
    );
    gh.factory<_i362.BlockedUsersBloc>(
      () => _i362.BlockedUsersBloc(
        gh<_i1054.ListBlockedUsersUseCase>(),
        gh<_i751.UnblockUserUseCase>(),
      ),
    );
    gh.factoryParam<_i126.AppealFormBloc, _i726.AppealTarget, dynamic>(
      (
        target,
        _,
      ) => _i126.AppealFormBloc(
        target,
        gh<_i226.CreateAppealUseCase>(),
        gh<_i965.PickEvidenceUseCase>(),
      ),
    );
    gh.lazySingleton<_i58.SubmitReportUseCase>(
      () => _i58.SubmitReportUseCase(
        gh<_i26.ReportsRepository>(),
        gh<_i268.EvidenceRepository>(),
        gh<_i892.PendingReportsStore>(),
        gh<_i491.UserBlocker>(),
      ),
    );
    gh.factoryParam<_i110.BlockConfirmationBloc, String, dynamic>(
      (
        userId,
        _,
      ) => _i110.BlockConfirmationBloc(
        userId,
        gh<_i995.BlockUserUseCase>(),
        gh<_i751.UnblockUserUseCase>(),
      ),
    );
    gh.lazySingleton<_i595.FlushPendingReportsUseCase>(
      () => _i595.FlushPendingReportsUseCase(
        gh<_i892.PendingReportsStore>(),
        gh<_i58.SubmitReportUseCase>(),
      ),
    );
    gh.factoryParam<_i828.ReportFormBloc, _i168.ReportTarget, dynamic>(
      (
        target,
        _,
      ) => _i828.ReportFormBloc(
        target,
        gh<_i716.ListReportCategoriesUseCase>(),
        gh<_i965.PickEvidenceUseCase>(),
        gh<_i58.SubmitReportUseCase>(),
      ),
    );
  }
}

class _$GuestReportsApiModule extends _i644.GuestReportsApiModule {}

class _$EvidenceApiModule extends _i267.EvidenceApiModule {}

class _$BlocksApiModule extends _i835.BlocksApiModule {}

class _$ReportsApiModule extends _i656.ReportsApiModule {}
