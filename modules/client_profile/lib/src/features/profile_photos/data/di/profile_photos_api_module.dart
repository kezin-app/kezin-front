import 'package:client_profile/src/features/profile_photos/data/api/kezin_profile_photos_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated photos client on the signed-in API client.
@module
abstract class ProfilePhotosApiModule {
  @lazySingleton
  KezinProfilePhotosApi profilePhotosApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinProfilePhotosApi.new);
}
