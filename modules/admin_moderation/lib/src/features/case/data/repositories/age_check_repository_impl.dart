import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/case/data/datasources/age_check_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/age_check_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AgeCheckRepository)
class AgeCheckRepositoryImpl implements AgeCheckRepository {
  AgeCheckRepositoryImpl(this._remoteDataSource);

  final AgeCheckRemoteDataSource _remoteDataSource;

  @override
  FutureEither<CaseAction> resolve(AgeCheckRequest request) async {
    final source = '$runtimeType.resolve';
    try {
      final response = await _remoteDataSource.resolve(
        actionId: request.actionId,
        body: api.AdminReportAgeCheckRequest(
          outcome: switch (request.resolution) {
            AgeCheckResolution.refuted =>
              api.AdminReportAgeCheckRequestOutcome.refuted,
            AgeCheckResolution.confirmedMinor =>
              api.AdminReportAgeCheckRequestOutcome.confirmedMinor,
          },
          ruleCode: api.AdminReportRuleCode(request.ruleCode ?? ''),
          reason: request.reason ?? '',
          evidenceRef: request.evidenceRef,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
