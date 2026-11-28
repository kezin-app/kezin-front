// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'admin_auth_router.dart';

/// generated route for
/// [AdminAuthWrapperScreen]
class AdminAuthWrapperRoute extends PageRouteInfo<void> {
  const AdminAuthWrapperRoute({List<PageRouteInfo>? children})
    : super(AdminAuthWrapperRoute.name, initialChildren: children);

  static const String name = 'AdminAuthWrapperRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminAuthWrapperScreen());
    },
  );
}

/// generated route for
/// [AdminPasswordSetupScreen]
class AdminPasswordSetupRoute
    extends PageRouteInfo<AdminPasswordSetupRouteArgs> {
  AdminPasswordSetupRoute({
    String? token,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminPasswordSetupRoute.name,
         args: AdminPasswordSetupRouteArgs(token: token, key: key),
         rawQueryParams: {'token': token},
         initialChildren: children,
       );

  static const String name = 'AdminPasswordSetupRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<AdminPasswordSetupRouteArgs>(
        orElse: () =>
            AdminPasswordSetupRouteArgs(token: queryParams.optString('token')),
      );
      return WrappedRoute(
        child: AdminPasswordSetupScreen(token: args.token, key: args.key),
      );
    },
  );
}

class AdminPasswordSetupRouteArgs {
  const AdminPasswordSetupRouteArgs({this.token, this.key});

  final String? token;

  final Key? key;

  @override
  String toString() {
    return 'AdminPasswordSetupRouteArgs{token: $token, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminPasswordSetupRouteArgs) return false;
    return token == other.token && key == other.key;
  }

  @override
  int get hashCode => token.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminSignInScreen]
class AdminSignInRoute extends PageRouteInfo<void> {
  const AdminSignInRoute({List<PageRouteInfo>? children})
    : super(AdminSignInRoute.name, initialChildren: children);

  static const String name = 'AdminSignInRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AdminSignInScreen();
    },
  );
}
