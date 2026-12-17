import 'package:client_safety/src/common/evidence/data/api/evidence_media_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated media client on the signed-in API client.
@module
abstract class EvidenceApiModule {
  @lazySingleton
  EvidenceMediaApi evidenceMediaApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(EvidenceMediaApi.new);
}
