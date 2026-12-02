import 'package:client_safety/src/features/blocks/data/api/kezin_blocks_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The block operations. A block answers 201 (new) or 200 (existing) with
/// the same body, so it goes through [ApiClient]; the generated client
/// accepts one status.
abstract interface class BlocksRemoteDataSource {
  Future<BlockEntryPageResponse> list();

  Future<BlockResponse> create(String userId);

  Future<void> delete(String userId);
}

@Singleton(as: BlocksRemoteDataSource)
class BlocksRemoteDataSourceImpl implements BlocksRemoteDataSource {
  BlocksRemoteDataSourceImpl(
    @Named('protectedApiClient') this._apiClient,
    this._api,
  );

  static const blocksPath = '/v1/blocks';
  static const pageSize = 100;

  final ApiClient _apiClient;
  final KezinBlocksApi _api;

  @override
  Future<BlockEntryPageResponse> list() =>
      _api.blocks.blocksListBlocks(pageNumber: 1, limit: pageSize);

  @override
  Future<BlockResponse> create(String userId) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      blocksPath,
      data: BlockCreateRequest(userId: userId).toJson(),
    );
    return BlockResponse.fromJson(
      response.data ?? (throw const FormatException('Missing block response')),
    );
  }

  @override
  Future<void> delete(String userId) =>
      _api.blocks.blocksDeleteBlock(blockedUserId: userId);
}
