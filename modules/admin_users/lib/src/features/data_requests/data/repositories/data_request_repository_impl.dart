import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/data_requests/data/datasources/data_request_remote_data_source.dart';
import 'package:admin_users/src/features/data_requests/data/mappers/data_request_mapper.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DataRequestRepository)
class DataRequestRepositoryImpl implements DataRequestRepository {
  DataRequestRepositoryImpl(this._remoteDataSource);

  final DataRequestRemoteDataSource _remoteDataSource;

  @override
  FutureEither<DataRequestPage> list(ListDataRequestsParams params) async {
    try {
      final response = await _remoteDataSource.list(
        userId: params.userId,
        page: params.page,
        limit: AdminUsersRules.pageSize,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.list'));
    }
  }

  @override
  FutureEither<DataRequest> create(CreateDataRequestParams params) async {
    try {
      final response = await _remoteDataSource.create(
        userId: params.userId,
        body: AdminDataSubjectRequestCreateRequest(
          kind: params.kind.toApi(),
          receivedVia: params.channel.toApi(),
          receivedAt: params.receivedAt ?? DateTime.now().toUtc(),
          note: params.note,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.create'));
    }
  }

  @override
  FutureEither<DataRequest> verify(VerifyDataRequestParams params) async {
    try {
      final response = await _remoteDataSource.verify(
        userId: params.userId,
        requestId: params.requestId,
        code: params.code,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.verify'));
    }
  }

  @override
  FutureEither<DataRequest> execute(ExecuteDataRequestParams params) async {
    try {
      final response = await _remoteDataSource.execute(
        userId: params.userId,
        requestId: params.requestId,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.execute'));
    }
  }
}
