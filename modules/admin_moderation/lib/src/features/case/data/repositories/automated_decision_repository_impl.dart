import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/automated_decision_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/appeal_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/automated_decision_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AutomatedDecisionRepository)
class AutomatedDecisionRepositoryImpl implements AutomatedDecisionRepository {
  AutomatedDecisionRepositoryImpl(this._remoteDataSource);

  final AutomatedDecisionRemoteDataSource _remoteDataSource;

  @override
  FutureEither<List<AutomatedDecision>> listForUser(String userId) async {
    final source = '$runtimeType.listForUser';
    try {
      final response = await _remoteDataSource.listForUser(userId);
      return Right([for (final item in response.items) item.toEntity()]);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
