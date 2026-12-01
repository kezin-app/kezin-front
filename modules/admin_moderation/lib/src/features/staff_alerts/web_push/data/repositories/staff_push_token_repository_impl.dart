import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/datasources/staff_push_token_remote_data_source.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StaffPushTokenRepository)
class StaffPushTokenRepositoryImpl implements StaffPushTokenRepository {
  StaffPushTokenRepositoryImpl(this._remoteDataSource);

  final StaffPushTokenRemoteDataSource _remoteDataSource;

  @override
  FutureEither<void> register(String token) async {
    final source = '$runtimeType.register';
    try {
      await _remoteDataSource.register(token);
      return const Right(null);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<void> unregister() async {
    final source = '$runtimeType.unregister';
    try {
      await _remoteDataSource.unregister();
      return const Right(null);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
