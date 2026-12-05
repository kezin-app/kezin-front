import 'dart:async';

import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/common/domain/rules/resolve_notification_target.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The screens tapped pushes open (BRQ-10 S1 step 4): the push that started
/// the app first, then every later tap. The item is marked read and the
/// badge follows (best effort, only while signed in); a push whose target
/// is gone or unknown opens nothing. The caller opens the contract through
/// the route registry, which asks for sign-in first when the session
/// expired (FR-008).
@lazySingleton
class WatchPushOpensUseCase {
  WatchPushOpensUseCase(this._gateway, this._notifications, this._unread);

  final PushGateway _gateway;
  final NotificationReadState _notifications;
  final NotificationUnreadTracker _unread;

  Stream<ClientRouteContract> call({required bool Function() signedIn}) {
    StreamSubscription<PushMessage?>? subscription;
    late final StreamController<PushMessage> messages;
    // The initial push, then the later taps; a plain controller, so a
    // cancel never waits on a pending tap.
    messages = StreamController<PushMessage>(
      onListen: () {
        subscription = Stream.fromFuture(_initial()).listen(
          (initial) {
            if (initial != null) messages.add(initial);
          },
          onDone: () => subscription = _gateway.openedMessages.listen(
            messages.add,
            onError: messages.addError,
            onDone: messages.close,
          ),
        );
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () => subscription?.cancel(),
    );
    return messages.stream
        .asyncMap((message) => _open(message, signedIn()))
        .where((contract) => contract != null)
        .cast<ClientRouteContract>();
  }

  /// The push that opened the app; none when it cannot be read.
  Future<PushMessage?> _initial() async =>
      (await _gateway.initialMessage()).getOrElse(() => null);

  Future<ClientRouteContract?> _open(PushMessage message, bool signedIn) async {
    final id = message.notificationId;
    if (signedIn && id != null) {
      final badge = await _notifications.markRead(id);
      badge.fold((_) {}, _unread.setCount);
    }
    return resolveNotificationTarget(message.target);
  }
}
