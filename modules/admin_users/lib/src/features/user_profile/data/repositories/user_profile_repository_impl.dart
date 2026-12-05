import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_tab_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/mappers/user_profile_mapper.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UserProfileRepository)
class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._remoteDataSource, this._tabDataSource);

  /// Rows per page of a profile list.
  static const pageSize = 20;

  final UserProfileRemoteDataSource _remoteDataSource;
  final UserTabRemoteDataSource _tabDataSource;

  @override
  FutureEither<UserProfile> getProfile({
    required String userId,
    required UserAccessReason accessReason,
    String? caseId,
  }) async {
    try {
      final response = await _remoteDataSource.getUser(
        userId: userId,
        accessReason: accessReason.toApi(),
        caseId: caseId,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.getProfile'));
    }
  }

  @override
  FutureEither<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
  }) async {
    try {
      return Right(
        await _tabDataSource.loadTab(
          userId: userId,
          tab: tab,
          page: page,
          limit: pageSize,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.loadTab'));
    }
  }
}
