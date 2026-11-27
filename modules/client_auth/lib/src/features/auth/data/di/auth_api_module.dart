import 'package:client_auth/src/features/auth/data/api/kezin_auth_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated `auth` client on the public (guest-callable) API client.
@module
abstract class AuthApiModule {
  @lazySingleton
  KezinAuthApi authApi(@Named('publicApiClient') ApiClient apiClient) =>
      apiClient.createGeneratedClient(KezinAuthApi.new);
}
