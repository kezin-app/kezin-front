import 'package:client_safety/src/features/blocks/data/api/blocks_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated blocks client on the signed-in API client.
@module
abstract class BlocksApiModule {
  @lazySingleton
  BlocksApi blocksApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(BlocksApi.new);
}
