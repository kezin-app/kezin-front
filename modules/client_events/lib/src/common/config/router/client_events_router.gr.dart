// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_events_router.dart';

/// generated route for
/// [EventEditorScreen]
class EventEditorRoute extends PageRouteInfo<EventEditorRouteArgs> {
  EventEditorRoute({
    required String ownerId,
    String? placeId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventEditorRoute.name,
         args: EventEditorRouteArgs(
           ownerId: ownerId,
           placeId: placeId,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EventEditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventEditorRouteArgs>();
      return WrappedRoute(
        child: EventEditorScreen(
          ownerId: args.ownerId,
          placeId: args.placeId,
          key: args.key,
        ),
      );
    },
  );
}

class EventEditorRouteArgs {
  const EventEditorRouteArgs({required this.ownerId, this.placeId, this.key});

  final String ownerId;

  final String? placeId;

  final Key? key;

  @override
  String toString() {
    return 'EventEditorRouteArgs{ownerId: $ownerId, placeId: $placeId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventEditorRouteArgs) return false;
    return ownerId == other.ownerId &&
        placeId == other.placeId &&
        key == other.key;
  }

  @override
  int get hashCode => ownerId.hashCode ^ placeId.hashCode ^ key.hashCode;
}

/// generated route for
/// [EventPageScreen]
class EventPageRoute extends PageRouteInfo<EventPageRouteArgs> {
  EventPageRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventPageRoute.name,
         args: EventPageRouteArgs(eventId: eventId, key: key),
         initialChildren: children,
       );

  static const String name = 'EventPageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventPageRouteArgs>();
      return WrappedRoute(
        child: EventPageScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class EventPageRouteArgs {
  const EventPageRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'EventPageRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventPageRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}
