import 'dart:async';

import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/usecases/push_watch_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The inline actions of pushes (Story 110.3), with the screen each one
/// opens, if any:
/// - N6 "I'm coming" records the Attendance Confirmation without opening
///   the app and marks the item read (BRQ-08 S2 step 1, BRQ-10 AC3). When it
///   fails, or nobody is signed in, the event page opens, where "I'm coming"
///   is offered again.
/// - "Turn off" on a marketing push opens the notification settings with
///   the C5 checkbox (BRQ-10 S2 step 3).
@lazySingleton
class WatchPushActionsUseCase
    implements StreamUseCase<ClientRouteContract, PushWatchParams> {
  WatchPushActionsUseCase(this._gateway, this._attendance, this._notifications);

  final PushGateway _gateway;
  final AttendanceConfirmer _attendance;
  final NotificationReadState _notifications;

  @override
  StreamEither<ClientRouteContract> connect(PushWatchParams params) => _gateway
      .actionTaps
      .asyncMap(
        (tap) => tap.fold<Future<Either<Failure, ClientRouteContract>?>>(
          (failure) => Future.value(Left(failure)),
          (tap) async {
            final contract = await _handle(tap, params.signedIn());
            return contract == null ? null : Right(contract);
          },
        ),
      )
      .where((result) => result != null)
      .cast<Either<Failure, ClientRouteContract>>();

  // The listener's cancel releases the gateway stream.
  @override
  Future<void> disconnect() async {}

  Future<ClientRouteContract?> _handle(PushActionTap tap, bool signedIn) async {
    switch (tap.action) {
      case PushAction.confirmAttendance:
        final eventId = tap.message.target.eventId;
        if (eventId == null) return null;
        if (!signedIn || !await _attendance.confirm(eventId)) {
          return EventRouteContract(eventId);
        }
        final id = tap.message.notificationId;
        if (id != null) await _notifications.markRead(id);
        return null;
      case PushAction.turnOffMarketing:
        return const NotificationSettingsRouteContract();
      case PushAction.unknown:
        return null;
    }
  }
}
