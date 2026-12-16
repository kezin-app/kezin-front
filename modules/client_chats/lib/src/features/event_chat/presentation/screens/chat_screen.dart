import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:client_chats/src/features/event_chat/presentation/widgets/chat_composer_bar.dart';
import 'package:client_chats/src/features/event_chat/presentation/widgets/chat_lifecycle_observer.dart';
import 'package:client_chats/src/features/event_chat/presentation/widgets/chat_message_list.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The chat of an event (BRQ-09 S1), opened by path (`ClientChatsPaths`). Back
/// returns to where the chat was opened (A12).
@RoutePage()
class ChatScreen extends StatelessWidget implements AutoRouteWrapper {
  const ChatScreen({@PathParam() required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<ChatBloc>(param1: eventId)..add(const ChatStarted()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => ChatLifecycleObserver(
    child: BlocListener<ChatBloc, ChatBlocState>(
      listenWhen: (previous, current) =>
          previous.status != ChatLoadStatus.ready &&
          current.status == ChatLoadStatus.ready,
      listener: (context, state) =>
          context.read<ChatBloc>().add(const ChatLiveStarted()),
      child: ScreenReturnListener(
        onReturn: (context) =>
            context.read<ChatBloc>().add(const ChatReturned()),
        child: const _ChatBody(),
      ),
    ),
  );
}

class _ChatBody extends StatelessWidget {
  const _ChatBody();

  @override
  Widget build(BuildContext context) => BlocConsumer<ChatBloc, ChatBlocState>(
    listenWhen: (previous, current) =>
        previous.notice != current.notice && current.notice != null,
    listener: (context, state) {
      final notice = state.notice;
      if (notice == null) return;
      final text = switch (notice.kind) {
        ChatNoticeKind.rateLimited => null,
        ChatNoticeKind.readOnly => context.l10n.chatReadOnlyNotice,
        ChatNoticeKind.notSent => context.l10n.chatNotSent,
      };
      if (text != null) {
        KezinSnackbar.show(context, message: text);
        context.read<ChatBloc>().add(const ChatNoticeShown());
      }
    },
    builder: (context, state) => Scaffold(
      appBar: KezinAppBar(
        title: state.chat?.eventTitle ?? context.l10n.chatTitle,
        onBack: () => unawaited(context.router.maybePop()),
      ),
      body: switch (state.status) {
        ChatLoadStatus.loading => const Center(
          child: KezinProgress(type: KezinProgressType.circular),
        ),
        ChatLoadStatus.failed => _ChatFailureView(
          failure: state.failure,
          retrying: state.retrying,
        ),
        ChatLoadStatus.ready => Column(
          children: [
            if (state.chat?.organizerBlocked ?? false)
              KezinBanner(
                title: context.l10n.chatOrganizerBlockedBanner,
                tone: KezinBannerTone.warning,
                layout: KezinBannerLayout.fullWidth,
              ),
            Expanded(child: ChatMessageList(state: state)),
            SafeArea(top: false, child: ChatComposerBar(state: state)),
          ],
        ),
      },
    ),
  );
}

class _ChatFailureView extends StatelessWidget {
  const _ChatFailureView({required this.failure, required this.retrying});

  final Failure? failure;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final current = failure;
    final reason = current is ChatFailure ? current.reason : null;
    return switch (reason) {
      ChatFailureReason.membersOnly => KezinStateView(
        illustration: StatusIllustration.locationOff,
        title: context.l10n.chatMembersOnlyTitle,
        description: context.l10n.chatMembersOnlyDescription,
      ),
      ChatFailureReason.notFound => KezinStateView(
        illustration: StatusIllustration.empty,
        title: context.l10n.chatNotFoundTitle,
        description: context.l10n.chatNotFoundDescription,
      ),
      _ => KezinStateView(
        illustration: StatusIllustration.serverError,
        title: context.l10n.chatLoadFailedTitle,
        description: context.l10n.chatLoadFailedDescription,
        actionLabel: context.l10n.chatRetryLoad,
        actionLoading: retrying,
        onAction: () => context.read<ChatBloc>().add(const ChatStarted()),
      ),
    };
  }
}
