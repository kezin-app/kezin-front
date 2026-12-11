// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_events_router.dart';

/// generated route for
/// [EventAddressSearchScreen]
class EventAddressSearchRoute extends PageRouteInfo<void> {
  const EventAddressSearchRoute({List<PageRouteInfo>? children})
    : super(EventAddressSearchRoute.name, initialChildren: children);

  static const String name = 'EventAddressSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const EventAddressSearchScreen();
    },
  );
}

/// generated route for
/// [EventCancelScreen]
class EventCancelRoute extends PageRouteInfo<EventCancelRouteArgs> {
  EventCancelRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventCancelRoute.name,
         args: EventCancelRouteArgs(eventId: eventId, key: key),
         rawPathParams: {'eventId': eventId},
         initialChildren: children,
       );

  static const String name = 'EventCancelRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EventCancelRouteArgs>(
        orElse: () =>
            EventCancelRouteArgs(eventId: pathParams.getString('eventId')),
      );
      return WrappedRoute(
        child: EventCancelScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class EventCancelRouteArgs {
  const EventCancelRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'EventCancelRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventCancelRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}

/// generated route for
/// [EventEditorScreen]
class EventEditorRoute extends PageRouteInfo<EventEditorRouteArgs> {
  EventEditorRoute({
    String? placeId,
    String? eventId,
    String? duplicateOf,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventEditorRoute.name,
         args: EventEditorRouteArgs(
           placeId: placeId,
           eventId: eventId,
           duplicateOf: duplicateOf,
           key: key,
         ),
         rawQueryParams: {
           'placeId': placeId,
           'eventId': eventId,
           'duplicateOf': duplicateOf,
         },
         initialChildren: children,
       );

  static const String name = 'EventEditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<EventEditorRouteArgs>(
        orElse: () => EventEditorRouteArgs(
          placeId: queryParams.optString('placeId'),
          eventId: queryParams.optString('eventId'),
          duplicateOf: queryParams.optString('duplicateOf'),
        ),
      );
      return WrappedRoute(
        child: EventEditorScreen(
          placeId: args.placeId,
          eventId: args.eventId,
          duplicateOf: args.duplicateOf,
          key: args.key,
        ),
      );
    },
  );
}

class EventEditorRouteArgs {
  const EventEditorRouteArgs({
    this.placeId,
    this.eventId,
    this.duplicateOf,
    this.key,
  });

  final String? placeId;

  final String? eventId;

  final String? duplicateOf;

  final Key? key;

  @override
  String toString() {
    return 'EventEditorRouteArgs{placeId: $placeId, eventId: $eventId, duplicateOf: $duplicateOf, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventEditorRouteArgs) return false;
    return placeId == other.placeId &&
        eventId == other.eventId &&
        duplicateOf == other.duplicateOf &&
        key == other.key;
  }

  @override
  int get hashCode =>
      placeId.hashCode ^ eventId.hashCode ^ duplicateOf.hashCode ^ key.hashCode;
}

/// generated route for
/// [EventOrganizerScreen]
class EventOrganizerRoute extends PageRouteInfo<EventOrganizerRouteArgs> {
  EventOrganizerRoute({
    required String eventId,
    DateTime? startAt,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventOrganizerRoute.name,
         args: EventOrganizerRouteArgs(
           eventId: eventId,
           startAt: startAt,
           key: key,
         ),
         rawPathParams: {'eventId': eventId},
         initialChildren: children,
       );

  static const String name = 'EventOrganizerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EventOrganizerRouteArgs>(
        orElse: () =>
            EventOrganizerRouteArgs(eventId: pathParams.getString('eventId')),
      );
      return WrappedRoute(
        child: EventOrganizerScreen(
          eventId: args.eventId,
          startAt: args.startAt,
          key: args.key,
        ),
      );
    },
  );
}

class EventOrganizerRouteArgs {
  const EventOrganizerRouteArgs({
    required this.eventId,
    this.startAt,
    this.key,
  });

  final String eventId;

  final DateTime? startAt;

  final Key? key;

  @override
  String toString() {
    return 'EventOrganizerRouteArgs{eventId: $eventId, startAt: $startAt, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventOrganizerRouteArgs) return false;
    return eventId == other.eventId &&
        startAt == other.startAt &&
        key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ startAt.hashCode ^ key.hashCode;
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
         rawPathParams: {'eventId': eventId},
         initialChildren: children,
       );

  static const String name = 'EventPageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<EventPageRouteArgs>(
        orElse: () =>
            EventPageRouteArgs(eventId: pathParams.getString('eventId')),
      );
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

/// generated route for
/// [EventPlaceDetailScreen]
class EventPlaceDetailRoute extends PageRouteInfo<EventPlaceDetailRouteArgs> {
  EventPlaceDetailRoute({
    required String placeId,
    DateTime? startAt,
    DateTime? endAt,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventPlaceDetailRoute.name,
         args: EventPlaceDetailRouteArgs(
           placeId: placeId,
           startAt: startAt,
           endAt: endAt,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EventPlaceDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventPlaceDetailRouteArgs>();
      return WrappedRoute(
        child: EventPlaceDetailScreen(
          placeId: args.placeId,
          startAt: args.startAt,
          endAt: args.endAt,
          key: args.key,
        ),
      );
    },
  );
}

class EventPlaceDetailRouteArgs {
  const EventPlaceDetailRouteArgs({
    required this.placeId,
    this.startAt,
    this.endAt,
    this.key,
  });

  final String placeId;

  final DateTime? startAt;

  final DateTime? endAt;

  final Key? key;

  @override
  String toString() {
    return 'EventPlaceDetailRouteArgs{placeId: $placeId, startAt: $startAt, endAt: $endAt, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventPlaceDetailRouteArgs) return false;
    return placeId == other.placeId &&
        startAt == other.startAt &&
        endAt == other.endAt &&
        key == other.key;
  }

  @override
  int get hashCode =>
      placeId.hashCode ^ startAt.hashCode ^ endAt.hashCode ^ key.hashCode;
}

/// generated route for
/// [EventPlacePickerScreen]
class EventPlacePickerRoute extends PageRouteInfo<EventPlacePickerRouteArgs> {
  EventPlacePickerRoute({
    String? categoryId,
    DateTime? startAt,
    DateTime? endAt,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventPlacePickerRoute.name,
         args: EventPlacePickerRouteArgs(
           categoryId: categoryId,
           startAt: startAt,
           endAt: endAt,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'EventPlacePickerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventPlacePickerRouteArgs>(
        orElse: () => const EventPlacePickerRouteArgs(),
      );
      return EventPlacePickerScreen(
        categoryId: args.categoryId,
        startAt: args.startAt,
        endAt: args.endAt,
        key: args.key,
      );
    },
  );
}

class EventPlacePickerRouteArgs {
  const EventPlacePickerRouteArgs({
    this.categoryId,
    this.startAt,
    this.endAt,
    this.key,
  });

  final String? categoryId;

  final DateTime? startAt;

  final DateTime? endAt;

  final Key? key;

  @override
  String toString() {
    return 'EventPlacePickerRouteArgs{categoryId: $categoryId, startAt: $startAt, endAt: $endAt, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventPlacePickerRouteArgs) return false;
    return categoryId == other.categoryId &&
        startAt == other.startAt &&
        endAt == other.endAt &&
        key == other.key;
  }

  @override
  int get hashCode =>
      categoryId.hashCode ^ startAt.hashCode ^ endAt.hashCode ^ key.hashCode;
}

/// generated route for
/// [InviteUsersScreen]
class InviteUsersRoute extends PageRouteInfo<InviteUsersRouteArgs> {
  InviteUsersRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         InviteUsersRoute.name,
         args: InviteUsersRouteArgs(eventId: eventId, key: key),
         rawPathParams: {'eventId': eventId},
         initialChildren: children,
       );

  static const String name = 'InviteUsersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<InviteUsersRouteArgs>(
        orElse: () =>
            InviteUsersRouteArgs(eventId: pathParams.getString('eventId')),
      );
      return WrappedRoute(
        child: InviteUsersScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class InviteUsersRouteArgs {
  const InviteUsersRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'InviteUsersRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! InviteUsersRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}

/// generated route for
/// [PlacePageScreen]
class PlacePageRoute extends PageRouteInfo<PlacePageRouteArgs> {
  PlacePageRoute({
    required String placeId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PlacePageRoute.name,
         args: PlacePageRouteArgs(placeId: placeId, key: key),
         rawPathParams: {'placeId': placeId},
         initialChildren: children,
       );

  static const String name = 'PlacePageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PlacePageRouteArgs>(
        orElse: () =>
            PlacePageRouteArgs(placeId: pathParams.getString('placeId')),
      );
      return WrappedRoute(
        child: PlacePageScreen(placeId: args.placeId, key: args.key),
      );
    },
  );
}

class PlacePageRouteArgs {
  const PlacePageRouteArgs({required this.placeId, this.key});

  final String placeId;

  final Key? key;

  @override
  String toString() {
    return 'PlacePageRouteArgs{placeId: $placeId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PlacePageRouteArgs) return false;
    return placeId == other.placeId && key == other.key;
  }

  @override
  int get hashCode => placeId.hashCode ^ key.hashCode;
}

/// generated route for
/// [PopularPlacesScreen]
class PopularPlacesRoute extends PageRouteInfo<void> {
  const PopularPlacesRoute({List<PageRouteInfo>? children})
    : super(PopularPlacesRoute.name, initialChildren: children);

  static const String name = 'PopularPlacesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PopularPlacesScreen();
    },
  );
}

/// generated route for
/// [PrivateInviteScreen]
class PrivateInviteRoute extends PageRouteInfo<PrivateInviteRouteArgs> {
  PrivateInviteRoute({
    required String token,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PrivateInviteRoute.name,
         args: PrivateInviteRouteArgs(token: token, key: key),
         rawPathParams: {'token': token},
         initialChildren: children,
       );

  static const String name = 'PrivateInviteRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PrivateInviteRouteArgs>(
        orElse: () =>
            PrivateInviteRouteArgs(token: pathParams.getString('token')),
      );
      return WrappedRoute(
        child: PrivateInviteScreen(token: args.token, key: args.key),
      );
    },
  );
}

class PrivateInviteRouteArgs {
  const PrivateInviteRouteArgs({required this.token, this.key});

  final String token;

  final Key? key;

  @override
  String toString() {
    return 'PrivateInviteRouteArgs{token: $token, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PrivateInviteRouteArgs) return false;
    return token == other.token && key == other.key;
  }

  @override
  int get hashCode => token.hashCode ^ key.hashCode;
}

/// generated route for
/// [PrivateLinkScreen]
class PrivateLinkRoute extends PageRouteInfo<PrivateLinkRouteArgs> {
  PrivateLinkRoute({
    required String eventId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PrivateLinkRoute.name,
         args: PrivateLinkRouteArgs(eventId: eventId, key: key),
         rawPathParams: {'eventId': eventId},
         initialChildren: children,
       );

  static const String name = 'PrivateLinkRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<PrivateLinkRouteArgs>(
        orElse: () =>
            PrivateLinkRouteArgs(eventId: pathParams.getString('eventId')),
      );
      return WrappedRoute(
        child: PrivateLinkScreen(eventId: args.eventId, key: args.key),
      );
    },
  );
}

class PrivateLinkRouteArgs {
  const PrivateLinkRouteArgs({required this.eventId, this.key});

  final String eventId;

  final Key? key;

  @override
  String toString() {
    return 'PrivateLinkRouteArgs{eventId: $eventId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PrivateLinkRouteArgs) return false;
    return eventId == other.eventId && key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ key.hashCode;
}
