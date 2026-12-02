// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_attendance_router.dart';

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
