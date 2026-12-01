// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_users_router.dart';

/// generated route for
/// [AdminAccountDeletionsScreen]
class AdminAccountDeletionsRoute extends PageRouteInfo<void> {
  const AdminAccountDeletionsRoute({List<PageRouteInfo>? children})
    : super(AdminAccountDeletionsRoute.name, initialChildren: children);

  static const String name = 'AdminAccountDeletionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminAccountDeletionsScreen());
    },
  );
}

/// generated route for
/// [AdminDataRequestsScreen]
class AdminDataRequestsRoute extends PageRouteInfo<AdminDataRequestsRouteArgs> {
  AdminDataRequestsRoute({
    required String userId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminDataRequestsRoute.name,
         args: AdminDataRequestsRouteArgs(userId: userId, key: key),
         rawPathParams: {'userId': userId},
         initialChildren: children,
       );

  static const String name = 'AdminDataRequestsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminDataRequestsRouteArgs>(
        orElse: () =>
            AdminDataRequestsRouteArgs(userId: pathParams.getString('userId')),
      );
      return WrappedRoute(
        child: AdminDataRequestsScreen(userId: args.userId, key: args.key),
      );
    },
  );
}

class AdminDataRequestsRouteArgs {
  const AdminDataRequestsRouteArgs({required this.userId, this.key});

  final String userId;

  final Key? key;

  @override
  String toString() {
    return 'AdminDataRequestsRouteArgs{userId: $userId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminDataRequestsRouteArgs) return false;
    return userId == other.userId && key == other.key;
  }

  @override
  int get hashCode => userId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminStaffAccountsScreen]
class AdminStaffAccountsRoute extends PageRouteInfo<void> {
  const AdminStaffAccountsRoute({List<PageRouteInfo>? children})
    : super(AdminStaffAccountsRoute.name, initialChildren: children);

  static const String name = 'AdminStaffAccountsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminStaffAccountsScreen());
    },
  );
}

/// generated route for
/// [AdminUserProfileScreen]
class AdminUserProfileRoute extends PageRouteInfo<AdminUserProfileRouteArgs> {
  AdminUserProfileRoute({
    required String userId,
    String? caseId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminUserProfileRoute.name,
         args: AdminUserProfileRouteArgs(
           userId: userId,
           caseId: caseId,
           key: key,
         ),
         rawPathParams: {'userId': userId},
         rawQueryParams: {'caseId': caseId},
         initialChildren: children,
       );

  static const String name = 'AdminUserProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AdminUserProfileRouteArgs>(
        orElse: () => AdminUserProfileRouteArgs(
          userId: pathParams.getString('userId'),
          caseId: queryParams.optString('caseId'),
        ),
      );
      return WrappedRoute(
        child: AdminUserProfileScreen(
          userId: args.userId,
          caseId: args.caseId,
          key: args.key,
        ),
      );
    },
  );
}

class AdminUserProfileRouteArgs {
  const AdminUserProfileRouteArgs({
    required this.userId,
    this.caseId,
    this.key,
  });

  final String userId;

  final String? caseId;

  final Key? key;

  @override
  String toString() {
    return 'AdminUserProfileRouteArgs{userId: $userId, caseId: $caseId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminUserProfileRouteArgs) return false;
    return userId == other.userId && caseId == other.caseId && key == other.key;
  }

  @override
  int get hashCode => userId.hashCode ^ caseId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminUserSearchScreen]
class AdminUserSearchRoute extends PageRouteInfo<void> {
  const AdminUserSearchRoute({List<PageRouteInfo>? children})
    : super(AdminUserSearchRoute.name, initialChildren: children);

  static const String name = 'AdminUserSearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminUserSearchScreen());
    },
  );
}
