import 'package:client_profile/src/features/delete_account/data/api/kezin_account_deletion_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated account deletion client on the signed-in API client.
@module
abstract class AccountDeletionApiModule {
  @lazySingleton
  KezinAccountDeletionApi accountDeletionApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(KezinAccountDeletionApi.new);
}
