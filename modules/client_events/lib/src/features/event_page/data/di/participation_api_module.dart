import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated participation client on the API client that sends the
/// bearer token: every operation belongs to a signed-in user.
@module
abstract class ParticipationApiModule {
  @lazySingleton
  KezinParticipationApi participationApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinParticipationApi.new);
}
