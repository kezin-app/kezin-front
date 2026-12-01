// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_compliance_router.dart';

/// generated route for
/// [AdminAccessLogScreen]
class AdminAccessLogRoute extends PageRouteInfo<void> {
  const AdminAccessLogRoute({List<PageRouteInfo>? children})
    : super(AdminAccessLogRoute.name, initialChildren: children);

  static const String name = 'AdminAccessLogRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminAccessLogScreen());
    },
  );
}

/// generated route for
/// [AdminActionLogScreen]
class AdminActionLogRoute extends PageRouteInfo<void> {
  const AdminActionLogRoute({List<PageRouteInfo>? children})
    : super(AdminActionLogRoute.name, initialChildren: children);

  static const String name = 'AdminActionLogRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminActionLogScreen());
    },
  );
}

/// generated route for
/// [AdminComplianceHomeScreen]
class AdminComplianceHomeRoute extends PageRouteInfo<void> {
  const AdminComplianceHomeRoute({List<PageRouteInfo>? children})
    : super(AdminComplianceHomeRoute.name, initialChildren: children);

  static const String name = 'AdminComplianceHomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminComplianceHomeScreen());
    },
  );
}
