import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/account_deletions/data/datasources/account_deletion_remote_data_source.dart';
import 'package:admin_users/src/features/account_deletions/data/mappers/account_deletion_mapper.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/domain/repositories/account_deletion_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountDeletionRepository)
class AccountDeletionRepositoryImpl implements AccountDeletionRepository {
  AccountDeletionRepositoryImpl(this._remoteDataSource);

  final AccountDeletionRemoteDataSource _remoteDataSource;

  @override
  FutureEither<AccountDeletionPage> list({required int page}) async {
    try {
      final response = await _remoteDataSource.list(
        page: page,
        limit: AdminUsersRules.pageSize,
      );
      return Right(
        AccountDeletionPage(
          items: [for (final item in response.items) item.toEntity()],
          page: response.pagination.page,
          totalPages: response.pagination.totalPages,
          totalItems: response.pagination.totalItems,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.list'));
    }
  }
}
