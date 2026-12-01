// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_moderation_router.dart';

/// generated route for
/// [AdminAgeReviewsScreen]
class AdminAgeReviewsRoute extends PageRouteInfo<void> {
  const AdminAgeReviewsRoute({List<PageRouteInfo>? children})
    : super(AdminAgeReviewsRoute.name, initialChildren: children);

  static const String name = 'AdminAgeReviewsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminAgeReviewsScreen());
    },
  );
}

/// generated route for
/// [AdminCaseGroupScreen]
class AdminCaseGroupRoute extends PageRouteInfo<AdminCaseGroupRouteArgs> {
  AdminCaseGroupRoute({
    required String groupId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminCaseGroupRoute.name,
         args: AdminCaseGroupRouteArgs(groupId: groupId, key: key),
         rawPathParams: {'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'AdminCaseGroupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminCaseGroupRouteArgs>(
        orElse: () =>
            AdminCaseGroupRouteArgs(groupId: pathParams.getString('groupId')),
      );
      return WrappedRoute(
        child: AdminCaseGroupScreen(groupId: args.groupId, key: args.key),
      );
    },
  );
}

class AdminCaseGroupRouteArgs {
  const AdminCaseGroupRouteArgs({required this.groupId, this.key});

  final String groupId;

  final Key? key;

  @override
  String toString() {
    return 'AdminCaseGroupRouteArgs{groupId: $groupId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminCaseGroupRouteArgs) return false;
    return groupId == other.groupId && key == other.key;
  }

  @override
  int get hashCode => groupId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminCaseScreen]
class AdminCaseRoute extends PageRouteInfo<AdminCaseRouteArgs> {
  AdminCaseRoute({
    required String caseId,
    bool applyAction = false,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminCaseRoute.name,
         args: AdminCaseRouteArgs(
           caseId: caseId,
           applyAction: applyAction,
           key: key,
         ),
         rawPathParams: {'caseId': caseId},
         rawQueryParams: {'applyAction': applyAction},
         initialChildren: children,
       );

  static const String name = 'AdminCaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AdminCaseRouteArgs>(
        orElse: () => AdminCaseRouteArgs(
          caseId: pathParams.getString('caseId'),
          applyAction: queryParams.getBool('applyAction', false),
        ),
      );
      return WrappedRoute(
        child: AdminCaseScreen(
          caseId: args.caseId,
          applyAction: args.applyAction,
          key: args.key,
        ),
      );
    },
  );
}

class AdminCaseRouteArgs {
  const AdminCaseRouteArgs({
    required this.caseId,
    this.applyAction = false,
    this.key,
  });

  final String caseId;

  final bool applyAction;

  final Key? key;

  @override
  String toString() {
    return 'AdminCaseRouteArgs{caseId: $caseId, applyAction: $applyAction, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminCaseRouteArgs) return false;
    return caseId == other.caseId &&
        applyAction == other.applyAction &&
        key == other.key;
  }

  @override
  int get hashCode => caseId.hashCode ^ applyAction.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminInvitationFileScreen]
class AdminInvitationFileRoute
    extends PageRouteInfo<AdminInvitationFileRouteArgs> {
  AdminInvitationFileRoute({
    required String groupId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminInvitationFileRoute.name,
         args: AdminInvitationFileRouteArgs(groupId: groupId, key: key),
         rawPathParams: {'groupId': groupId},
         initialChildren: children,
       );

  static const String name = 'AdminInvitationFileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminInvitationFileRouteArgs>(
        orElse: () => AdminInvitationFileRouteArgs(
          groupId: pathParams.getString('groupId'),
        ),
      );
      return WrappedRoute(
        child: AdminInvitationFileScreen(groupId: args.groupId, key: args.key),
      );
    },
  );
}

class AdminInvitationFileRouteArgs {
  const AdminInvitationFileRouteArgs({required this.groupId, this.key});

  final String groupId;

  final Key? key;

  @override
  String toString() {
    return 'AdminInvitationFileRouteArgs{groupId: $groupId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminInvitationFileRouteArgs) return false;
    return groupId == other.groupId && key == other.key;
  }

  @override
  int get hashCode => groupId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminQueueScreen]
class AdminQueueRoute extends PageRouteInfo<void> {
  const AdminQueueRoute({List<PageRouteInfo>? children})
    : super(AdminQueueRoute.name, initialChildren: children);

  static const String name = 'AdminQueueRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminQueueScreen());
    },
  );
}

/// generated route for
/// [AdminStaffAlertsScreen]
class AdminStaffAlertsRoute extends PageRouteInfo<void> {
  const AdminStaffAlertsRoute({List<PageRouteInfo>? children})
    : super(AdminStaffAlertsRoute.name, initialChildren: children);

  static const String name = 'AdminStaffAlertsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminStaffAlertsScreen());
    },
  );
}

/// generated route for
/// [AdminStopWordsScreen]
class AdminStopWordsRoute extends PageRouteInfo<void> {
  const AdminStopWordsRoute({List<PageRouteInfo>? children})
    : super(AdminStopWordsRoute.name, initialChildren: children);

  static const String name = 'AdminStopWordsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminStopWordsScreen());
    },
  );
}

/// generated route for
/// [AdminUserActionScreen]
class AdminUserActionRoute extends PageRouteInfo<AdminUserActionRouteArgs> {
  AdminUserActionRoute({
    required String userId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminUserActionRoute.name,
         args: AdminUserActionRouteArgs(userId: userId, key: key),
         rawPathParams: {'userId': userId},
         initialChildren: children,
       );

  static const String name = 'AdminUserActionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminUserActionRouteArgs>(
        orElse: () =>
            AdminUserActionRouteArgs(userId: pathParams.getString('userId')),
      );
      return WrappedRoute(
        child: AdminUserActionScreen(userId: args.userId, key: args.key),
      );
    },
  );
}

class AdminUserActionRouteArgs {
  const AdminUserActionRouteArgs({required this.userId, this.key});

  final String userId;

  final Key? key;

  @override
  String toString() {
    return 'AdminUserActionRouteArgs{userId: $userId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminUserActionRouteArgs) return false;
    return userId == other.userId && key == other.key;
  }

  @override
  int get hashCode => userId.hashCode ^ key.hashCode;
}
