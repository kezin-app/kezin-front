import 'dart:async';

import 'package:client_chats/client_chats.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Keeps the My events tab badge current (BRQ-08 R7; Story 109.3): reads the
/// total of unread chat messages when a user is signed in and each time the
/// app returns to the foreground, and forgets it at sign-out. Without a
/// [ChatUnreadTracker] in the container (a test shell) it does nothing.
class ChatBadgeSync extends StatefulWidget {
  const ChatBadgeSync({required this.child, super.key});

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
    if (context.read<UserBloc>().state.user == null) return;
    unawaited(sl<RefreshChatBadgeUseCase>()(const NoParams()));
  }

  @override
  Widget build(BuildContext context) => BlocListener<UserBloc, UserState>(
    listenWhen: (previous, current) => previous.user?.id != current.user?.id,
    listener: (context, state) {
      if (state.user == null) {
        if (sl.isRegistered<ChatUnreadTracker>()) {
          sl<ChatUnreadTracker>().clear();
        }
      } else {
        _refresh();
      }
    },
    child: widget.child,
  );
}
