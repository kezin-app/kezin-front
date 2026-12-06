import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The `admin_app_configs_*` operations of the parameters and the working
/// calendar: answers with the generated client's types or throws what it
/// throws (a `DioException`).
abstract class ServerConfigRemoteDataSource {
  Future<AdminAppParameterPageResponse> listParameters({
    required int pageNumber,
    required int limit,
  });

  Future<AdminAppParameter> updateParameter(
    String key,
    AdminAppParameterUpdateRequest body,
  );

  Future<AdminAppCalendarDayPageResponse> listCalendarDays({
    required int pageNumber,
    required int limit,
  });

  Future<AdminAppCalendarDay> updateCalendarDay(
    String day,
    AdminAppCalendarDayUpdateRequest body,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: ServerConfigRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class ServerConfigRemoteDataSourceImpl implements ServerConfigRemoteDataSource {
  ServerConfigRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAppParameterPageResponse> listParameters({
    required int pageNumber,
    required int limit,
  }) => _api.adminAppConfigs.adminAppConfigsListParameters(
    pageNumber: pageNumber,
    limit: limit,
  );

  @override
  Future<AdminAppParameter> updateParameter(
    String key,
    AdminAppParameterUpdateRequest body,
  ) => _api.adminAppConfigs.adminAppConfigsUpdateParameter(
    key: key,
    body: body,
  );

  @override
  Future<AdminAppCalendarDayPageResponse> listCalendarDays({
    required int pageNumber,
    required int limit,
  }) => _api.adminAppConfigs.adminAppConfigsListCalendarDays(
    pageNumber: pageNumber,
    limit: limit,
  );

  @override
  Future<AdminAppCalendarDay> updateCalendarDay(
    String day,
    AdminAppCalendarDayUpdateRequest body,
  ) => _api.adminAppConfigs.adminAppConfigsUpdateCalendarDay(
    day: day,
    body: body,
  );
}
