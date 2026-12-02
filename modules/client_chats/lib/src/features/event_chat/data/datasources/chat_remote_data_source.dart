import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The `chats_*` operations of the `/v1` contract, answered as the decoded
/// JSON of the response. The contract's `ChatMessage` is a discriminated
/// union and the socket frames are JSON text, so the data layer reads the
/// maps itself (see `ChatMapper`).
abstract interface class ChatRemoteDataSource {
  Future<DataMap> getByEvent(String eventId);

  Future<DataMap> listMessages(
    String chatId, {
    required int limit,
    DateTime? before,
    DateTime? after,
  });

  Future<DataMap> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  });

  Future<DataMap> updateReadMarker(String chatId, String lastReadMessageId);

  /// `plans_get_badge`.
  Future<DataMap> getBadge();
}

@Singleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(@Named('protectedApiClient') this._client);

  final ApiClient _client;

  @override
  Future<DataMap> getByEvent(String eventId) async {
    final response = await _client.get<DataMap>(
      '/v1/chats/events/${Uri.encodeComponent(eventId)}/chat',
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> listMessages(
    String chatId, {
    required int limit,
    DateTime? before,
    DateTime? after,
  }) async {
    final response = await _client.get<DataMap>(
      '/v1/chats/${Uri.encodeComponent(chatId)}/messages',
      queryParameters: {
        'limit': limit,
        'sorting_method': after == null ? 'desc' : 'asc',
        'sort_key': 'created_at',
        if (before != null)
          'before_created_at': before.toUtc().toIso8601String(),
        if (after != null) 'after_created_at': after.toUtc().toIso8601String(),
      },
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  }) async {
    final response = await _client.post<DataMap>(
      '/v1/chats/${Uri.encodeComponent(chatId)}/messages',
      data: {'text': text},
      options: ApiOptions(headers: {'Idempotency-Key': clientMessageId}),
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> updateReadMarker(
    String chatId,
    String lastReadMessageId,
  ) async {
    final response = await _client.put<DataMap>(
      '/v1/chats/${Uri.encodeComponent(chatId)}/read-marker',
      data: {'last_read_message_id': lastReadMessageId},
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> getBadge() async {
    final response = await _client.get<DataMap>('/v1/plans/badge');
    return response.data ?? const {};
  }
}
