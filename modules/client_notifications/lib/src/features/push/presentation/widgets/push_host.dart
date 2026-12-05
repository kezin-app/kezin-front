import 'dart:async';

import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/unregister_push_token_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_foreground_push_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_actions_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_opens_use_case.dart';
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_token_rotation_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// Push for the whole app (BRQ-10 S1, Story 110.2), placed above the
/// navigator by the client app:
/// - registers this device's token at launch and at each sign-in, and again
///   when FCM rotates it;
/// - removes it just before sign-out, while the session is still valid;
/// - keeps the badge and an open center current for pushes received while
///   the app is open;
/// - runs the inline actions of pushes (N6 "I'm coming", Story 110.3);
/// - hands the screen of a tapped push, or of an action that needs one, to
///   [onOpen], which routes it through the route registry (sign-in first
///   when the session expired).
///
/// Without the use cases in the container (a test shell) it does nothing.
class PushHost extends StatefulWidget {
  const PushHost({
    required this.signedIn,
    required this.onOpen,
    required this.child,
    super.key,
  });

  final bool signedIn;
  final void Function(ClientRouteContract contract) onOpen;
  final Widget child;

  @override
  State<PushHost> createState() => _PushHostState();
}

class _PushHostState extends State<PushHost> {
  final List<StreamSubscription<Object?>> _subscriptions = [];
  SignOutHooks? _hooks;

  @override
  void initState() {
    super.initState();
    if (!sl.isRegistered<WatchPushOpensUseCase>()) return;
    bool signedIn() => mounted && widget.signedIn;
    _subscriptions
      ..add(
        sl<WatchPushOpensUseCase>()(signedIn: signedIn)
            .listen((contract) => widget.onOpen(contract), onError: _ignore),
      )
      ..add(
        sl<WatchPushActionsUseCase>()(
          signedIn: signedIn,
        ).listen((contract) => widget.onOpen(contract), onError: _ignore),
      )
      ..add(sl<WatchForegroundPushUseCase>()().listen(null, onError: _ignore))
      ..add(
        sl<WatchPushTokenRotationUseCase>()(signedIn: signedIn)
            .listen(null, onError: _ignore),
      );
    if (sl.isRegistered<SignOutHooks>()) {
      _hooks = sl<SignOutHooks>()..add(_unregister);
    }
    if (widget.signedIn) _sync();
  }

  @override
  void didUpdateWidget(PushHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.signedIn && !oldWidget.signedIn) _sync();
  }

  @override
  void dispose() {
    _hooks?.remove(_unregister);
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  void _sync() {
    if (!sl.isRegistered<SyncPushTokenUseCase>()) return;
    unawaited(sl<SyncPushTokenUseCase>()(const SyncPushTokenParams()));
  }

  Future<void> _unregister() async {
    if (!widget.signedIn) return;
    await sl<UnregisterPushTokenUseCase>()(const NoParams());
  }

  static void _ignore(Object error) {}

  @override
  Widget build(BuildContext context) => widget.child;
}
