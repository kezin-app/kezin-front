import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/legal_hold_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/data/mappers/legal_hold_mapper.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/legal_hold_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LegalHoldRepository)
class LegalHoldRepositoryImpl implements LegalHoldRepository {
  LegalHoldRepositoryImpl(this._remoteDataSource);

  final LegalHoldRemoteDataSource _remoteDataSource;

  @override
  FutureEither<UserLegalHold> place(PlaceLegalHoldParams params) async {
    try {
      final response = await _remoteDataSource.place(
        userId: params.userId,
        reason: params.reason,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.place'));
    }
  }

  @override
  FutureEither<UserLegalHold> release(ReleaseLegalHoldParams params) async {
    try {
      final response = await _remoteDataSource.release(
        userId: params.userId,
        holdId: params.holdId,
        reason: params.reason,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: '$runtimeType.release'));
    }
  }
}
