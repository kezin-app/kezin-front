import 'package:client_chats/src/features/event_chat/presentation/blocs/chat/chat_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Closes the chat's socket when the app goes to the background and
/// connects again, with a catch-up, when it returns (BRQ-09 S1; Story 109.2).
class ChatLifecycleObserver extends StatefulWidget {
  const ChatLifecycleObserver({required this.child, super.key});

  final Widget child;

  @override
  State<ChatLifecycleObserver> createState() => _ChatLifecycleObserverState();
}

class _ChatLifecycleObserverState extends State<ChatLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bloc = context.read<ChatBloc>();
    switch (state) {
      case AppLifecycleState.resumed:
        bloc.add(const ChatLiveStarted());
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        bloc.add(const ChatLiveStopped());
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
