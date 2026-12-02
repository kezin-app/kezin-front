import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated reports client on the signed-in API client.
@module
abstract class ReportsApiModule {
  @lazySingleton
  KezinReportsApi reportsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinReportsApi.new);
}
