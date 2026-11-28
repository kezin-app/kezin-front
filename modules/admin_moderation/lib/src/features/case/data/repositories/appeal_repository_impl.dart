import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/appeal_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/appeal_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/appeal_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppealRepository)
class AppealRepositoryImpl implements AppealRepository {
  AppealRepositoryImpl(this._remoteDataSource);

  final AppealRemoteDataSource _remoteDataSource;

  @override
  FutureEither<CaseDetail> decideAppeal(AppealDecisionRequest request) async {
    final source = '$runtimeType.decideAppeal';
    try {
      final response = await _remoteDataSource.decideAppeal(
        caseId: request.caseId,
        body: request.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
