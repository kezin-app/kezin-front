import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:client_chats/src/features/event_chat/presentation/widgets/chat_message_tile.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The messages, newest at the bottom (BRQ-09 S1 steps 1, 4). The list runs
/// in reverse so it stays at the newest message; reaching its far end loads
/// the next older page.
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({required this.state, super.key});

  final ChatBlocState state;

  static const double _loadMoreExtent = 200;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    if (messages.isEmpty) return const _EmptyChat();
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (metrics.maxScrollExtent - metrics.pixels < _loadMoreExtent) {
          context.read<ChatBloc>().add(const ChatOlderRequested());
        }
        return false;
      },
      child: ListView.separated(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(
          KezinSpacing.spacing16,
          KezinSpacing.spacing16,
          KezinSpacing.spacing16,
          KezinSpacing.spacing24,
        ),
        itemCount: messages.length + (state.loadingOlder ? 1 : 0),
        separatorBuilder: (context, index) =>
            const SizedBox(height: KezinSpacing.spacing12),
        itemBuilder: (context, index) {
          if (index >= messages.length) {
            return const Center(
              child: KezinProgress(type: KezinProgressType.circular),
            );
          }
          final message = messages[messages.length - 1 - index];
          return ChatMessageTile(
            key: ValueKey(message.messageId),
            message: message,
            retryLoading:
                message is ChatUserMessage &&
                message.clientMessageId == state.resendingKey,
            onRetry: (key) =>
                context.read<ChatBloc>().add(ChatRetryPressed(key)),
          );
        },
      ),
    );
  }
}

/// The empty chat. It scrolls, so a composer grown by a long draft or large
/// text leaves it room to overflow nowhere.
class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: KezinStateView(
            illustration: StatusIllustration.empty,
            title: context.l10n.chatEmptyTitle,
            description: context.l10n.chatEmptyDescription,
          ),
        ),
      ),
    ),
  );
}
