import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/presentation/helpers/chat_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One item of the chat list: a [KezinMessageBubble], the "Check links
/// before opening" hint under a message with a link (BRQ-09 R2), or the
/// muted line of a system message (A3).
class ChatMessageTile extends StatelessWidget {
  const ChatMessageTile({required this.message, this.onRetry, super.key});

  final ChatMessage message;

  /// Called with the key of a message that was not sent.
  final ValueChanged<String>? onRetry;

  @override
  Widget build(BuildContext context) => switch (message) {
    final ChatUserMessage user => _UserTile(message: user, onRetry: onRetry),
    final ChatRemovedMessage removed => _RemovedTile(message: removed),
    final ChatSystemMessage system => _SystemTile(message: system),
  };
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.message, required this.onRetry});

  final ChatUserMessage message;
  final ValueChanged<String>? onRetry;

  @override
  Widget build(BuildContext context) {
    final key = message.clientMessageId;
    final retry = onRetry;
    final outgoing = message.isOwn;
    return Column(
      crossAxisAlignment: outgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing4,
      children: [
        KezinMessageBubble(
          direction: outgoing
              ? KezinMessageDirection.outgoing
              : KezinMessageDirection.incoming,
          message: message.text,
          time: chatTimeLabel(message.createdAt),
          author: outgoing ? null : message.authorName,
          authorLabel: !outgoing && message.authorIsOrganizer
              ? context.l10n.chatOrganizerLabel
              : null,
          delivery: switch (message.delivery) {
            ChatDelivery.sending => KezinMessageDelivery.sending,
            ChatDelivery.sent => KezinMessageDelivery.sent,
            ChatDelivery.failed => KezinMessageDelivery.failed,
          },
          retryLabel: context.l10n.chatRetry,
          onRetry: key == null || retry == null ? null : () => retry(key),
        ),
        if (message.containsLink)
          Text(
            context.l10n.chatLinkWarning,
            style: context.kezinText.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _RemovedTile extends StatelessWidget {
  const _RemovedTile({required this.message});

  final ChatRemovedMessage message;

  @override
  Widget build(BuildContext context) => Align(
    alignment: message.isOwn
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: KezinMessageBubble(
      direction: message.isOwn
          ? KezinMessageDirection.outgoing
          : KezinMessageDirection.incoming,
      message: context.l10n.chatRemovedMessage,
      time: chatTimeLabel(message.createdAt),
      removed: true,
    ),
  );
}

class _SystemTile extends StatelessWidget {
  const _SystemTile({required this.message});

  final ChatSystemMessage message;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      message.text,
      textAlign: TextAlign.center,
      style: context.kezinText.bodyMedium?.copyWith(
        color: context.kezinColors.onSurfaceVariant,
      ),
    ),
  );
}
