import 'package:client_profile/src/features/my_requests/data/api/kezin_requests_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated requests client on the signed-in API client.
@module
abstract class RequestsApiModule {
  @lazySingleton
  KezinRequestsApi requestsApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinRequestsApi.new);
}
