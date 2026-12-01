// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_analytics_router.dart';

/// generated route for
/// [AdminFunnelScreen]
class AdminFunnelRoute extends PageRouteInfo<void> {
  const AdminFunnelRoute({List<PageRouteInfo>? children})
    : super(AdminFunnelRoute.name, initialChildren: children);

  static const String name = 'AdminFunnelRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminFunnelScreen());
    },
  );
}

/// generated route for
/// [AdminMetricsScreen]
class AdminMetricsRoute extends PageRouteInfo<void> {
  const AdminMetricsRoute({List<PageRouteInfo>? children})
    : super(AdminMetricsRoute.name, initialChildren: children);

  static const String name = 'AdminMetricsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminMetricsScreen());
    },
  );
}

/// generated route for
/// [AdminUserCountsScreen]
class AdminUserCountsRoute extends PageRouteInfo<void> {
  const AdminUserCountsRoute({List<PageRouteInfo>? children})
    : super(AdminUserCountsRoute.name, initialChildren: children);

  static const String name = 'AdminUserCountsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminUserCountsScreen());
    },
  );
}
