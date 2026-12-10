import 'dart:async';

import 'package:auto_route/auto_route.dart';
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
  const ChatMessageTile({
    required this.message,
    this.onRetry,
    this.retryLoading = false,
    super.key,
  });

  final ChatMessage message;

  /// Called with the key of a message that was not sent.
  final ValueChanged<String>? onRetry;

  /// The resend of this message runs: its Retry button loads.
  final bool retryLoading;

  @override
  Widget build(BuildContext context) => switch (message) {
    final ChatUserMessage user => _UserTile(
      message: user,
      onRetry: onRetry,
      retryLoading: retryLoading,
    ),
    final ChatRemovedMessage removed => _RemovedTile(message: removed),
    final ChatSystemMessage system => _SystemTile(message: system),
  };
}

class _UserTile extends StatelessWidget {
  const _UserTile({
    required this.message,
    required this.onRetry,
    required this.retryLoading,
  });

  final ChatUserMessage message;
  final ValueChanged<String>? onRetry;
  final bool retryLoading;

  /// The long-press menu of another member's message: report and block by
  /// path (BRQ-09 S2, S3, FR-092). Null for an own message or one without the
  /// author's id.
  VoidCallback? _actions(BuildContext context) {
    final authorId = message.authorId;
    if (message.isOwn || authorId == null) return null;
    final items = [
      KezinMenuItem(
        label: context.l10n.chatMessageReport,
        onSelected: () => unawaited(
          context.router.pushPath(
            ClientSafetyPaths.reportOf(
              kind: ReportTargetKind.message.name,
              targetId: message.messageId,
              subject: message.authorName,
              authorId: authorId,
              authorName: message.authorName,
            ),
          ),
        ),
      ),
      KezinMenuItem(
        label: context.l10n.chatMessageBlock(message.authorName),
        destructive: true,
        onSelected: () => unawaited(
          context.router.pushPath(
            ClientSafetyPaths.blockOf(
              userId: authorId,
              name: message.authorName,
            ),
          ),
        ),
      ),
    ];
    return () => unawaited(KezinMenu.show(context, items: items));
  }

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
          retryLoading: retryLoading,
          onActions: _actions(context),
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
