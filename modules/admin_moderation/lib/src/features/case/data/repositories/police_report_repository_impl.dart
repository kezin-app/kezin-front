import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/case/data/datasources/police_report_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/police_report_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PoliceReportRepository)
class PoliceReportRepositoryImpl implements PoliceReportRepository {
  PoliceReportRepositoryImpl(this._remoteDataSource);

  final PoliceReportRemoteDataSource _remoteDataSource;

  @override
  FutureEither<PoliceReport> record(PoliceReportRequest request) async {
    final source = '$runtimeType.record';
    try {
      final response = await _remoteDataSource.record(
        caseId: request.caseId,
        body: api.AdminReportPoliceReportRequest(
          policeReportRef: request.reference,
          reportedAt: request.reportedAt.toUtc(),
          note: request.note,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
