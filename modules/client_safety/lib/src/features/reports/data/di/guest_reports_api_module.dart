import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated reports client on the API client without a token: the
/// guest operations of Story 111.2.
@module
abstract class GuestReportsApiModule {
  @Named('guestReportsApi')
  @lazySingleton
  KezinReportsApi guestReportsApi(
    @Named('publicApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinReportsApi.new);
}
