// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_auth_router.dart';

/// generated route for
/// [AuthCodeScreen]
class AuthCodeRoute extends PageRouteInfo<AuthCodeRouteArgs> {
  AuthCodeRoute({
    required PhoneNumber phone,
    required SmsCodeRequest request,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AuthCodeRoute.name,
         args: AuthCodeRouteArgs(phone: phone, request: request, key: key),
         initialChildren: children,
       );

  static const String name = 'AuthCodeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AuthCodeRouteArgs>();
      return WrappedRoute(
        child: AuthCodeScreen(
          phone: args.phone,
          request: args.request,
          key: args.key,
        ),
      );
    },
  );
}

class AuthCodeRouteArgs {
  const AuthCodeRouteArgs({
    required this.phone,
    required this.request,
    this.key,
  });

  final PhoneNumber phone;

  final SmsCodeRequest request;

  final Key? key;

  @override
  String toString() {
    return 'AuthCodeRouteArgs{phone: $phone, request: $request, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AuthCodeRouteArgs) return false;
    return phone == other.phone && request == other.request && key == other.key;
  }

  @override
  int get hashCode => phone.hashCode ^ request.hashCode ^ key.hashCode;
}

/// generated route for
/// [AuthPhoneScreen]
class AuthPhoneRoute extends PageRouteInfo<void> {
  const AuthPhoneRoute({List<PageRouteInfo>? children})
    : super(AuthPhoneRoute.name, initialChildren: children);

  static const String name = 'AuthPhoneRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AuthPhoneScreen());
    },
  );
}

/// generated route for
/// [AuthRegistrationPlaceholderScreen]
class AuthRegistrationPlaceholderRoute extends PageRouteInfo<void> {
  const AuthRegistrationPlaceholderRoute({List<PageRouteInfo>? children})
    : super(AuthRegistrationPlaceholderRoute.name, initialChildren: children);

  static const String name = 'AuthRegistrationPlaceholderRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthRegistrationPlaceholderScreen();
    },
  );
}

/// generated route for
/// [AuthWrapperScreen]
class AuthWrapperRoute extends PageRouteInfo<void> {
  const AuthWrapperRoute({List<PageRouteInfo>? children})
    : super(AuthWrapperRoute.name, initialChildren: children);

  static const String name = 'AuthWrapperRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthWrapperScreen();
    },
  );
}
