// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_events_router.dart';

/// generated route for
/// [AdminEventScreen]
class AdminEventRoute extends PageRouteInfo<AdminEventRouteArgs> {
  AdminEventRoute({
    required String eventId,
    String? caseId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminEventRoute.name,
         args: AdminEventRouteArgs(eventId: eventId, caseId: caseId, key: key),
         rawPathParams: {'eventId': eventId},
         rawQueryParams: {'caseId': caseId},
         initialChildren: children,
       );

  static const String name = 'AdminEventRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AdminEventRouteArgs>(
        orElse: () => AdminEventRouteArgs(
          eventId: pathParams.getString('eventId'),
          caseId: queryParams.optString('caseId'),
        ),
      );
      return WrappedRoute(
        child: AdminEventScreen(
          eventId: args.eventId,
          caseId: args.caseId,
          key: args.key,
        ),
      );
    },
  );
}

class AdminEventRouteArgs {
  const AdminEventRouteArgs({required this.eventId, this.caseId, this.key});

  final String eventId;

  final String? caseId;

  final Key? key;

  @override
  String toString() {
    return 'AdminEventRouteArgs{eventId: $eventId, caseId: $caseId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminEventRouteArgs) return false;
    return eventId == other.eventId &&
        caseId == other.caseId &&
        key == other.key;
  }

  @override
  int get hashCode => eventId.hashCode ^ caseId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminEventsScreen]
class AdminEventsRoute extends PageRouteInfo<void> {
  const AdminEventsRoute({List<PageRouteInfo>? children})
    : super(AdminEventsRoute.name, initialChildren: children);

  static const String name = 'AdminEventsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminEventsScreen());
    },
  );
}
