import 'dart:async';

import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Keeps the Notifications tab badge current (BRQ-10 R6, AC17; Story 110.1):
/// reads the unread count when a user is signed in and each time the app
/// returns to the foreground, and forgets it at sign-out. Without the use
/// case in the container (a test shell) it does nothing.
class NotificationBadgeSync extends StatefulWidget {
  const NotificationBadgeSync({required this.child, super.key});

  final Widget child;

  @override
  State<NotificationBadgeSync> createState() => _NotificationBadgeSyncState();
}

class _NotificationBadgeSyncState extends State<NotificationBadgeSync>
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
    if (!mounted || !sl.isRegistered<RefreshNotificationBadgeUseCase>()) {
      return;
    }
    if (context.read<UserBloc>().state.user == null) return;
    unawaited(sl<RefreshNotificationBadgeUseCase>()(const NoParams()));
  }

  @override
  Widget build(BuildContext context) => BlocListener<UserBloc, UserState>(
    listenWhen: (previous, current) => previous.user?.id != current.user?.id,
    listener: (context, state) {
      if (state.user != null) {
        _refresh();
      } else if (sl.isRegistered<NotificationUnreadTracker>()) {
        sl<NotificationUnreadTracker>().clear();
      }
    },
    child: widget.child,
  );
}
