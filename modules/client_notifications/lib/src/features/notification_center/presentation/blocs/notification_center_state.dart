part of 'notification_center_bloc.dart';

enum NotificationCenterStatus { loading, ready, failed }

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.status = NotificationCenterStatus.loading,
    this.items = const [],
    this.fromCache = false,
    this.failure,
    this.opening,
  });

  final NotificationCenterStatus status;

  /// Newest first.
  final List<AppNotification> items;

  /// The list is the copy kept on the device (BRQ-10 A9).
  final bool fromCache;
  final Failure? failure;

  /// The screen a tap opens, once.
  final ClientRouteContract? opening;

  NotificationCenterState copyWith({
    NotificationCenterStatus? status,
    List<AppNotification>? items,
    bool? fromCache,
    Failure? failure,
    ClientRouteContract? opening,
    bool clearOpening = false,
  }) => NotificationCenterState(
    status: status ?? this.status,
    items: items ?? this.items,
    fromCache: fromCache ?? this.fromCache,
    failure: status == NotificationCenterStatus.ready
        ? null
        : failure ?? this.failure,
    opening: clearOpening ? null : opening ?? this.opening,
  );

  @override
  List<Object?> get props => [status, items, fromCache, failure, opening];
}
