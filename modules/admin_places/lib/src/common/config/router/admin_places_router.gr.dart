// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_places_router.dart';

/// generated route for
/// [AdminPlaceFormScreen]
class AdminPlaceFormRoute extends PageRouteInfo<AdminPlaceFormRouteArgs> {
  AdminPlaceFormRoute({
    required String placeId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminPlaceFormRoute.name,
         args: AdminPlaceFormRouteArgs(placeId: placeId, key: key),
         rawPathParams: {'placeId': placeId},
         initialChildren: children,
       );

  static const String name = 'AdminPlaceFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminPlaceFormRouteArgs>(
        orElse: () =>
            AdminPlaceFormRouteArgs(placeId: pathParams.getString('placeId')),
      );
      return WrappedRoute(
        child: AdminPlaceFormScreen(placeId: args.placeId, key: args.key),
      );
    },
  );
}

class AdminPlaceFormRouteArgs {
  const AdminPlaceFormRouteArgs({required this.placeId, this.key});

  final String placeId;

  final Key? key;

  @override
  String toString() {
    return 'AdminPlaceFormRouteArgs{placeId: $placeId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminPlaceFormRouteArgs) return false;
    return placeId == other.placeId && key == other.key;
  }

  @override
  int get hashCode => placeId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminPlacesScreen]
class AdminPlacesRoute extends PageRouteInfo<void> {
  const AdminPlacesRoute({List<PageRouteInfo>? children})
    : super(AdminPlacesRoute.name, initialChildren: children);

  static const String name = 'AdminPlacesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminPlacesScreen());
    },
  );
}
