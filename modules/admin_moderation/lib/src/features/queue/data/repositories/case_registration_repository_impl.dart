import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/case_registration_remote_data_source.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/case_registration_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CaseRegistrationRepository)
class CaseRegistrationRepositoryImpl implements CaseRegistrationRepository {
  CaseRegistrationRepositoryImpl(this._remoteDataSource);

  final CaseRegistrationRemoteDataSource _remoteDataSource;

  @override
  FutureEither<RegisteredCase> register(CaseRegistration registration) async {
    final source = '$runtimeType.register';
    try {
      final isGuest = registration.kind == CaseRegistrationKind.guestComplaint;
      final response = await _remoteDataSource.register(
        api.AdminReportCaseRegisterRequest(
          kind: isGuest
              ? api.AdminReportCaseRegisterRequestKind.guestComplaint
              : api.AdminReportCaseRegisterRequestKind.staffReport,
          reporterEmail: isGuest ? registration.reporterEmail : null,
          receivedAt: registration.receivedAt ?? DateTime.now().toUtc(),
          targetType: switch (registration.targetType) {
            ReportTargetType.event => api.AdminReportTargetType.event,
            ReportTargetType.user => api.AdminReportTargetType.user,
            ReportTargetType.avatar => api.AdminReportTargetType.avatar,
            ReportTargetType.coverPhoto => api.AdminReportTargetType.coverPhoto,
            ReportTargetType.message => api.AdminReportTargetType.message,
            ReportTargetType.invitation => api.AdminReportTargetType.invitation,
            ReportTargetType.platform => api.AdminReportTargetType.platform,
            ReportTargetType.photo => api.AdminReportTargetType.photo,
          },
          targetId: registration.targetId,
          category: api.AdminReportCategoryCode(
            (registration.categoryCode ?? '').toLowerCase(),
          ),
          description: registration.description,
        ),
      );
      return Right(
        RegisteredCase(
          caseId: response.caseId,
          caseNumber: response.caseNumber,
          dueAt: response.dueAt,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
