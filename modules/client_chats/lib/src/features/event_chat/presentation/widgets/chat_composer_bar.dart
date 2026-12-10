import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:client_chats/src/features/event_chat/domain/rules/chat_text_rules.dart';
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:client_chats/src/features/event_chat/presentation/helpers/chat_format.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The composer of the chat (BRQ-09 S1 step 2, A5-A7): disabled with its
/// reason while the chat is closed, the account is restricted or sending is
/// paused; the counter shows near and over the 2 000-character limit.
class ChatComposerBar extends StatefulWidget {
  const ChatComposerBar({required this.state, super.key});

  final ChatBlocState state;

  @override
  State<ChatComposerBar> createState() => _ChatComposerBarState();
}

class _ChatComposerBarState extends State<ChatComposerBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text;
    if (!ChatTextRules.isSendable(text)) return;
    context.read<ChatBloc>().add(ChatSendPressed(text));
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final chat = state.chat;
    final until = state.restrictedUntil;
    final notice = state.notice;
    final pausedUntil = notice?.until;
    final paused =
        notice?.kind == ChatNoticeKind.rateLimited &&
        (pausedUntil == null || pausedUntil.isAfter(DateTime.now()));
    final reason = _reason(context, state, paused);
    final enabled = chat != null && chat.canWrite && until == null && !paused;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final text = _controller.text;
        final length = ChatTextRules.normalize(text).length;
        final sendable = ChatTextRules.isSendable(text);
        return KezinMessageComposer(
          controller: _controller,
          placeholder: context.l10n.chatComposerPlaceholder,
          onSend: enabled && sendable ? _send : null,
          enabled: enabled,
          // The progress of a send is the loading state of the send button.
          sending: state.sending,
          disabledReason: reason,
          counterText: ChatTextRules.showsCounter(text)
              ? context.l10n.chatCounter(length, ChatTextRules.maxLength)
              : null,
          counterError: ChatTextRules.isTooLong(text),
        );
      },
    );
  }

  String? _reason(BuildContext context, ChatBlocState state, bool paused) {
    final until = state.restrictedUntil;
    if (until != null) {
      final locale = Localizations.localeOf(context).toLanguageTag();
      return context.l10n.chatRestrictedUntil(chatDateLabel(until, locale));
    }
    if (paused) return context.l10n.chatRateLimited;
    final chat = state.chat;
    if (chat != null && !chat.canWrite) return context.l10n.chatClosed;
    return null;
  }
}
