import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/staff_accounts/data/datasources/staff_account_remote_data_source.dart';
import 'package:admin_users/src/features/staff_accounts/data/mappers/staff_account_mapper.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

@LazySingleton(as: StaffAccountRepository)
class StaffAccountRepositoryImpl implements StaffAccountRepository {
  StaffAccountRepositoryImpl(this._remoteDataSource);

  final StaffAccountRemoteDataSource _remoteDataSource;

  @override
  FutureEither<OpenedStaffAccounts> list({
    required int page,
    required String selfUserId,
  }) async {
    try {
      final response = await _remoteDataSource.list(
        page: page,
        limit: AdminUsersRules.pageSize,
      );
      return Right(
        OpenedStaffAccounts(
          accounts: [for (final item in response.items) item.toEntity()],
          page: response.pagination.page,
          totalPages: response.pagination.totalPages,
          totalItems: response.pagination.totalItems,
          selfUserId: selfUserId,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.list'));
    }
  }

  @override
  FutureEither<StaffAccountCreated> create(
    CreateStaffAccountParams params,
  ) async {
    try {
      final response = await _remoteDataSource.create(
        AdminStaffAccountCreateRequest(
          email: params.email,
          displayName: params.displayName,
          role: params.role.toApi(),
          isEmergency: params.isEmergency,
        ),
      );
      return Right(
        StaffAccountCreated(
          account: response.account.toEntity(),
          setupLink: response.setup.toEntity(),
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.create'));
    }
  }

  @override
  FutureEither<StaffActionOutcome> apply(
    StaffAccountActionParams params,
  ) async {
    try {
      final userId = params.userId;
      final reason = params.reason;
      final outcome = switch (params.kind) {
        StaffAccountActionKind.changeRole => StaffActionOutcome(
          account: (await _remoteDataSource.changeRole(
            userId: userId,
            role: (params.role ?? AdminStaffRole.support).toApi(),
            reason: reason,
          )).toEntity(),
        ),
        StaffAccountActionKind.disable => StaffActionOutcome(
          account: (await _remoteDataSource.disable(
            userId: userId,
            reason: reason,
          )).toEntity(),
        ),
        StaffAccountActionKind.enable => StaffActionOutcome(
          account: (await _remoteDataSource.enable(
            userId: userId,
            reason: reason,
          )).toEntity(),
        ),
        StaffAccountActionKind.revokeSessions => StaffActionOutcome(
          revokedSessions: (await _remoteDataSource.revokeSessions(
            userId: userId,
            reason: reason,
          )).revokedSessions,
        ),
        StaffAccountActionKind.reissueSetupLink => StaffActionOutcome(
          setupLink: (await _remoteDataSource.reissueSetupLink(
            userId: userId,
            reason: reason,
          )).toEntity(),
        ),
      };
      return Right(outcome);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.apply'));
    }
  }
}
