import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/commercial_badge_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/commercial_badge_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CommercialBadgeRepository)
class CommercialBadgeRepositoryImpl implements CommercialBadgeRepository {
  CommercialBadgeRepositoryImpl(this._remoteDataSource);

  final CommercialBadgeRemoteDataSource _remoteDataSource;

  @override
  FutureEither<CommercialBadge> set(CommercialBadgeParams params) async {
    try {
      final response = await _remoteDataSource.set(
        userId: params.userId,
        isCommercial: params.isCommercial,
        reason: params.reason,
      );
      return Right(
        CommercialBadge(
          isCommercial: response.isCommercial,
          setBy: switch (response.commercialSetBy) {
            AdminUserCommercialBadgeResponseCommercialSetBy.user =>
              UserCommercialSetBy.user,
            AdminUserCommercialBadgeResponseCommercialSetBy.moderator =>
              UserCommercialSetBy.moderator,
            null => null,
          },
          setAt: response.commercialSetAt,
        ),
      );
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.set'));
    }
  }
}
