import 'package:client_profile/src/features/profile_editor/data/api/kezin_profile_editor_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated profile-editor client on the signed-in API client.
@module
abstract class ProfileEditorApiModule {
  @lazySingleton
  KezinProfileEditorApi profileEditorApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinProfileEditorApi.new);
}
