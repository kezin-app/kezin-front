import 'package:client_auth/src/features/risk_acknowledgment/data/api/kezin_risk_acknowledgment_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated risk-acknowledgment client on the API client that sends the
/// bearer token: both operations belong to a signed-in user.
@module
abstract class RiskAcknowledgmentApiModule {
  @lazySingleton
  KezinRiskAcknowledgmentApi riskAcknowledgmentApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinRiskAcknowledgmentApi.new);
}
