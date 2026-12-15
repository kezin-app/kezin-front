import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/missing_when_malformed.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CaseRepository)
class CaseRepositoryImpl implements CaseRepository {
  CaseRepositoryImpl(this._remoteDataSource, this._staffDataSource);

  /// Cases per page of a list.
  static const pageSize = 20;

  final CaseRemoteDataSource _remoteDataSource;
  final AssignableStaffRemoteDataSource _staffDataSource;

  @override
  FutureEither<CaseDetail> getCase(String caseId) async {
    final source = '$runtimeType.getCase';
    try {
      return Right((await _remoteDataSource.getCase(caseId)).toEntity());
    } on Object catch (error) {
      return Left(
        missingWhenMalformed(
          error.toAdminApiFailure(source: source),
          errorCode: 'REPORT_CASE_NOT_FOUND',
        ),
      );
    }
  }

  @override
  FutureEither<CaseListPage> listCases({
    required CaseListQuery query,
    required int page,
  }) async {
    final source = '$runtimeType.listCases';
    try {
      final response = await _remoteDataSource.listCases(
        CaseListRemoteRequest(
          pageNumber: page,
          limit: pageSize,
          caseGroupId: query.caseGroupId,
          reporterUserId: query.reporterUserId,
          targetOwnerUserId: query.targetOwnerUserId,
          caseNumber: query.caseNumber,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<CaseDetail> assignCase({
    required String caseId,
    required String? assigneeStaffId,
  }) async {
    final source = '$runtimeType.assignCase';
    try {
      final response = await _remoteDataSource.assignCase(
        caseId: caseId,
        assigneeStaffId: assigneeStaffId,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<CaseDetail> triageCase({
    required String caseId,
    required ReportSeverity severity,
    required String? note,
  }) async {
    final source = '$runtimeType.triageCase';
    try {
      final response = await _remoteDataSource.triageCase(
        caseId: caseId,
        severity: severity.toApi(),
        note: note,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<List<ReportStaffRef>> listAssignableStaff() async {
    final source = '$runtimeType.listAssignableStaff';
    try {
      return Right(await _staffDataSource.listAssignableStaff());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
