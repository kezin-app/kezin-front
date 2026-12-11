import 'dart:async';

import 'package:client_chats/src/features/event_chat/domain/usecases/refresh_chat_badge_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// Keeps the My events tab badge current (BRQ-08 R7; Story 109.3): reads the
/// total of unread chat messages when a user is signed in at start, each
/// time the app returns to the foreground and when the signed-in user
/// changes, and forgets it when [userId] becomes null (sign-out). A guest
/// ([userId] null) sends nothing. Without a [RefreshChatBadgeUseCase] in the
/// container (a test shell) it does nothing.
///
/// It draws only its [child]; the user comes from the caller, not from a
/// bloc.
class ChatBadgeSync extends StatefulWidget {
  const ChatBadgeSync({required this.userId, required this.child, super.key});

  /// The id of the signed-in user, or null for a guest.
  final String? userId;
  final Widget child;

  @override
  State<ChatBadgeSync> createState() => _ChatBadgeSyncState();
}

class _ChatBadgeSyncState extends State<ChatBadgeSync>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void didUpdateWidget(ChatBadgeSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId == widget.userId) return;
    if (widget.userId == null) {
      if (sl.isRegistered<ChatUnreadTracker>()) {
        sl<ChatUnreadTracker>().clear();
      }
    } else {
      _refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted || !sl.isRegistered<RefreshChatBadgeUseCase>()) return;
    if (widget.userId == null) return;
    unawaited(sl<RefreshChatBadgeUseCase>()(const NoParams()));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
