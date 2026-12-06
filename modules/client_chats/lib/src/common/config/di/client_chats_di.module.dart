// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_chats/src/common/config/di/chat_socket_module.dart'
    as _i33;
import 'package:client_chats/src/common/config/di/chat_unread_module.dart'
    as _i460;
import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart'
    as _i700;
import 'package:client_chats/src/features/event_chat/data/repositories/chat_repository_impl.dart'
    as _i760;
import 'package:client_chats/src/features/event_chat/data/repositories/local_pending_message_repository.dart'
    as _i555;
import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart'
    as _i122;
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart'
    as _i608;
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart'
    as _i306;
import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart'
    as _i259;
import 'package:client_chats/src/features/event_chat/domain/usecases/discard_pending_message_use_case.dart'
    as _i852;
import 'package:client_chats/src/features/event_chat/domain/usecases/load_older_messages_use_case.dart'
    as _i110;
import 'package:client_chats/src/features/event_chat/domain/usecases/mark_chat_read_use_case.dart'
    as _i317;
import 'package:client_chats/src/features/event_chat/domain/usecases/open_chat_use_case.dart'
    as _i18;
import 'package:client_chats/src/features/event_chat/domain/usecases/refresh_chat_badge_use_case.dart'
    as _i787;
import 'package:client_chats/src/features/event_chat/domain/usecases/send_chat_message_use_case.dart'
    as _i662;
import 'package:client_chats/src/features/event_chat/domain/usecases/watch_chat_use_case.dart'
    as _i400;
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart'
    as _i884;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientChatsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final chatUnreadModule = _$ChatUnreadModule();
    final chatSocketModule = _$ChatSocketModule();
    gh.lazySingleton<_i811.ChatUnreadTracker>(
      () => chatUnreadModule.chatUnreadTracker(),
    );
    gh.singleton<_i700.ChatRemoteDataSource>(
      () => _i700.ChatRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i259.PendingMessageRepository>(
      () => _i555.LocalPendingMessageRepository(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i122.WebSocketChatGateway>(
      () => _i122.WebSocketChatGateway(
        gh<_i494.TokenStorage>(),
        gh<_i700.ChatRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i852.DiscardPendingMessageUseCase>(
      () => _i852.DiscardPendingMessageUseCase(
        gh<_i259.PendingMessageRepository>(),
      ),
    );
    gh.singleton<_i306.ChatSocketGateway>(
      () =>
          chatSocketModule.chatSocketGateway(gh<_i122.WebSocketChatGateway>()),
    );
    gh.singleton<_i608.ChatRepository>(
      () => _i760.ChatRepositoryImpl(
        gh<_i700.ChatRemoteDataSource>(),
        gh<_i122.WebSocketChatGateway>(),
      ),
    );
    gh.lazySingleton<_i18.OpenChatUseCase>(
      () => _i18.OpenChatUseCase(
        gh<_i608.ChatRepository>(),
        gh<_i259.PendingMessageRepository>(),
        gh<_i811.ChatUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i662.SendChatMessageUseCase>(
      () => _i662.SendChatMessageUseCase(
        gh<_i608.ChatRepository>(),
        gh<_i259.PendingMessageRepository>(),
      ),
    );
    gh.lazySingleton<_i110.LoadOlderMessagesUseCase>(
      () => _i110.LoadOlderMessagesUseCase(gh<_i608.ChatRepository>()),
    );
    gh.lazySingleton<_i317.MarkChatReadUseCase>(
      () => _i317.MarkChatReadUseCase(gh<_i608.ChatRepository>()),
    );
    gh.lazySingleton<_i787.RefreshChatBadgeUseCase>(
      () => _i787.RefreshChatBadgeUseCase(
        gh<_i608.ChatRepository>(),
        gh<_i811.ChatUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i400.WatchChatUseCase>(
      () => _i400.WatchChatUseCase(
        gh<_i608.ChatRepository>(),
        gh<_i306.ChatSocketGateway>(),
        gh<_i811.ChatUnreadTracker>(),
      ),
    );
    gh.factoryParam<_i884.ChatBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i884.ChatBloc(
        eventId,
        gh<_i18.OpenChatUseCase>(),
        gh<_i110.LoadOlderMessagesUseCase>(),
        gh<_i662.SendChatMessageUseCase>(),
        gh<_i400.WatchChatUseCase>(),
        gh<_i317.MarkChatReadUseCase>(),
      ),
    );
  }
}

class _$ChatUnreadModule extends _i460.ChatUnreadModule {}

class _$ChatSocketModule extends _i33.ChatSocketModule {}
