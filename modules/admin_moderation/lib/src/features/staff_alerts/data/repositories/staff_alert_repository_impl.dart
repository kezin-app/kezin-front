import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/staff_alert_remote_data_source.dart';
import 'package:admin_moderation/src/features/staff_alerts/data/mappers/staff_alert_mapper.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StaffAlertRepository)
class StaffAlertRepositoryImpl implements StaffAlertRepository {
  StaffAlertRepositoryImpl(this._remoteDataSource);

  final StaffAlertRemoteDataSource _remoteDataSource;

  @override
  FutureEither<StaffAlertPage> list({
    required int page,
    int limit = StaffAlertRules.pageSize,
    bool unreadOnly = false,
    bool background = false,
  }) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: limit,
        unreadOnly: unreadOnly,
        background: background,
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<StaffAlert> markRead(String alertId) async {
    final source = '$runtimeType.markRead';
    try {
      final response = await _remoteDataSource.markRead(alertId);
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
