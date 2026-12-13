import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/action_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/action_request_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/action_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ActionRepository)
class ActionRepositoryImpl implements ActionRepository {
  ActionRepositoryImpl(this._remoteDataSource);

  final ActionRemoteDataSource _remoteDataSource;

  @override
  FutureEither<CaseAction> createAction(ActionRequest request) async {
    final source = '$runtimeType.createAction';
    try {
      final response = await _remoteDataSource.createAction(request.toApi());
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<CaseAction> getAction(String actionId) async {
    final source = '$runtimeType.getAction';
    try {
      final response = await _remoteDataSource.getAction(actionId);
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
