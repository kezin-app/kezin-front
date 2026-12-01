import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_users/src/common/data/mappers/admin_user_status_mapper.dart';
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/data/datasources/user_search_remote_data_source.dart';
import 'package:admin_users/src/features/user_search/data/mappers/user_search_mapper.dart';
import 'package:admin_users/src/features/user_search/data/models/user_search_remote_request.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';
import 'package:admin_users/src/features/user_search/domain/repositories/user_search_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: UserSearchRepository)
class UserSearchRepositoryImpl implements UserSearchRepository {
  UserSearchRepositoryImpl(this._remoteDataSource);

  /// Items per page.
  static const pageSize = 20;

  /// Newest accounts first (the contract's default).
  static const sortKey = 'created_at';

  final UserSearchRemoteDataSource _remoteDataSource;

  @override
  FutureEither<UserSearchPage> search({
    required int page,
    String? text,
    UserSearchBy searchBy = UserSearchBy.auto,
    List<AdminUserStatus> statuses = const [],
  }) async {
    final source = '$runtimeType.search';
    try {
      final response = await _remoteDataSource.listUsers(
        UserSearchRemoteRequest(
          pageNumber: page,
          limit: pageSize,
          sortKey: sortKey,
          sortingMethod: api.AdminUsersListAccountDeletionsSortingMethod.desc,
          searchBy: searchBy.toApi(),
          q: text,
          status: statuses.isEmpty
              ? null
              : [for (final status in statuses) status.toApi()],
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
