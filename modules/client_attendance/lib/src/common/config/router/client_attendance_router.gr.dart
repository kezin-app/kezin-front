// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_attendance_router.dart';

/// generated route for
/// [CheckOffScreen]
class CheckOffRoute extends PageRouteInfo<CheckOffRouteArgs> {
  CheckOffRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         CheckOffRoute.name,
         args: CheckOffRouteArgs(eventId: eventId, key: key),
         initialChildren: children,
       );

  static const String name = 'CheckOffRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CheckOffRouteArgs>();
      return WrappedRoute(
        child: CheckOffScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class CheckOffRouteArgs {
  const CheckOffRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'CheckOffRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CheckOffRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}

/// generated route for
/// [EventQrScreen]
class EventQrRoute extends PageRouteInfo<EventQrRouteArgs> {
  EventQrRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventQrRoute.name,
         args: EventQrRouteArgs(eventId: eventId, key: key),
         initialChildren: children,
       );

  static const String name = 'EventQrRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventQrRouteArgs>();
      return WrappedRoute(
        child: EventQrScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class EventQrRouteArgs {
  const EventQrRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'EventQrRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventQrRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}

/// generated route for
/// [ScannerScreen]
class ScannerRoute extends PageRouteInfo<ScannerRouteArgs> {
  ScannerRoute({
    required String eventId,
    required String userId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ScannerRoute.name,
         args: ScannerRouteArgs(eventId: eventId, userId: userId, key: key),
         initialChildren: children,
       );

  static const String name = 'ScannerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ScannerRouteArgs>();
      return WrappedRoute(
        child: ScannerScreen(
          eventId: args.eventId,
          userId: args.userId,
          key: args.key,
        ),
      );
    },
  );
}

class ScannerRouteArgs {
  const ScannerRouteArgs({
    required this.eventId,
    required this.userId,
    this.key,
  });

  final String eventId;

  final String userId;

  final Key? key;

  @override
  String toString() {
    return 'ScannerRouteArgs{eventId: $eventId, userId: $userId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ScannerRouteArgs) return false;
    return eventId == other.eventId &&
        userId == other.userId &&
        key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ userId.hashCode ^ key.hashCode;
}
