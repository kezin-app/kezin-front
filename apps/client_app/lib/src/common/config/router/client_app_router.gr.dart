// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_app_router.dart';

/// generated route for
/// [DeletionNoticeGateScreen]
class DeletionNoticeGateRoute extends PageRouteInfo<void> {
  const DeletionNoticeGateRoute({List<PageRouteInfo>? children})
    : super(DeletionNoticeGateRoute.name, initialChildren: children);

  static const String name = 'DeletionNoticeGateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DeletionNoticeGateScreen();
    },
  );
}

/// generated route for
/// [FeedTabScreen]
class FeedTabRoute extends PageRouteInfo<void> {
  const FeedTabRoute({List<PageRouteInfo>? children})
    : super(FeedTabRoute.name, initialChildren: children);

  static const String name = 'FeedTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FeedTabScreen();
    },
  );
}

/// generated route for
/// [MainNavigationScreen]
class MainNavigationRoute extends PageRouteInfo<void> {
  const MainNavigationRoute({List<PageRouteInfo>? children})
    : super(MainNavigationRoute.name, initialChildren: children);

  static const String name = 'MainNavigationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MainNavigationScreen();
    },
  );
}

/// generated route for
/// [MyEventsTabScreen]
class MyEventsTabRoute extends PageRouteInfo<void> {
  const MyEventsTabRoute({List<PageRouteInfo>? children})
    : super(MyEventsTabRoute.name, initialChildren: children);

  static const String name = 'MyEventsTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MyEventsTabScreen();
    },
  );
}

/// generated route for
/// [NotificationsTabScreen]
class NotificationsTabRoute extends PageRouteInfo<void> {
  const NotificationsTabRoute({List<PageRouteInfo>? children})
    : super(NotificationsTabRoute.name, initialChildren: children);

  static const String name = 'NotificationsTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationsTabScreen();
    },
  );
}

/// generated route for
/// [ProfileTabScreen]
class ProfileTabRoute extends PageRouteInfo<void> {
  const ProfileTabRoute({List<PageRouteInfo>? children})
    : super(ProfileTabRoute.name, initialChildren: children);

  static const String name = 'ProfileTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileTabScreen();
    },
  );
}

/// generated route for
/// [ProfileWallScreen]
class ProfileWallRoute extends PageRouteInfo<ProfileWallRouteArgs> {
  ProfileWallRoute({
    required String userId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ProfileWallRoute.name,
         args: ProfileWallRouteArgs(userId: userId, key: key),
         rawPathParams: {'userId': userId},
         initialChildren: children,
       );

  static const String name = 'ProfileWallRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ProfileWallRouteArgs>(
        orElse: () =>
            ProfileWallRouteArgs(userId: pathParams.getString('userId')),
      );
      return ProfileWallScreen(userId: args.userId, key: args.key);
    },
  );
}

class ProfileWallRouteArgs {
  const ProfileWallRouteArgs({required this.userId, this.key});

  final String userId;

  final Key? key;

  @override
  String toString() {
    return 'ProfileWallRouteArgs{userId: $userId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProfileWallRouteArgs) return false;
    return userId == other.userId && key == other.key;
  }

  @override
  int get hashCode => userId.hashCode ^ key.hashCode;
}

/// generated route for
/// [RequestWallScreen]
class RequestWallRoute extends PageRouteInfo<RequestWallRouteArgs> {
  RequestWallRoute({
    required String requestId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         RequestWallRoute.name,
         args: RequestWallRouteArgs(requestId: requestId, key: key),
         rawPathParams: {'requestId': requestId},
         initialChildren: children,
       );

  static const String name = 'RequestWallRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<RequestWallRouteArgs>(
        orElse: () =>
            RequestWallRouteArgs(requestId: pathParams.getString('requestId')),
      );
      return RequestWallScreen(requestId: args.requestId, key: args.key);
    },
  );
}

class RequestWallRouteArgs {
  const RequestWallRouteArgs({required this.requestId, this.key});

  final String requestId;

  final Key? key;

  @override
  String toString() {
    return 'RequestWallRouteArgs{requestId: $requestId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RequestWallRouteArgs) return false;
    return requestId == other.requestId && key == other.key;
  }

  @override
  int get hashCode => requestId.hashCode ^ key.hashCode;
}

/// generated route for
/// [RootNavigationScreen]
class RootNavigationRoute extends PageRouteInfo<void> {
  const RootNavigationRoute({List<PageRouteInfo>? children})
    : super(RootNavigationRoute.name, initialChildren: children);

  static const String name = 'RootNavigationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RootNavigationScreen();
    },
  );
}

/// generated route for
/// [SignInGateScreen]
class SignInGateRoute extends PageRouteInfo<void> {
  const SignInGateRoute({List<PageRouteInfo>? children})
    : super(SignInGateRoute.name, initialChildren: children);

  static const String name = 'SignInGateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SignInGateScreen();
    },
  );
}

/// generated route for
/// [SignUpGateScreen]
class SignUpGateRoute extends PageRouteInfo<void> {
  const SignUpGateRoute({List<PageRouteInfo>? children})
    : super(SignUpGateRoute.name, initialChildren: children);

  static const String name = 'SignUpGateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SignUpGateScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [UserProfileScreen]
class UserProfileRoute extends PageRouteInfo<void> {
  const UserProfileRoute({List<PageRouteInfo>? children})
    : super(UserProfileRoute.name, initialChildren: children);

  static const String name = 'UserProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const UserProfileScreen());
    },
  );
}
