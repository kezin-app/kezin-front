// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_safety_router.dart';

/// generated route for
/// [GuestComplaintScreen]
class GuestComplaintRoute extends PageRouteInfo<GuestComplaintRouteArgs> {
  GuestComplaintRoute({
    required ReportRouteContract contract,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         GuestComplaintRoute.name,
         args: GuestComplaintRouteArgs(contract: contract, key: key),
         initialChildren: children,
       );

  static const String name = 'GuestComplaintRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GuestComplaintRouteArgs>();
      return WrappedRoute(
        child: GuestComplaintScreen(contract: args.contract, key: args.key),
      );
    },
  );
}

class GuestComplaintRouteArgs {
  const GuestComplaintRouteArgs({required this.contract, this.key});

  final ReportRouteContract contract;

  final Key? key;

  @override
  String toString() {
    return 'GuestComplaintRouteArgs{contract: $contract, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GuestComplaintRouteArgs) return false;
    return contract == other.contract && key == other.key;
  }

  @override
  int get hashCode => contract.hashCode ^ key.hashCode;
}

/// generated route for
/// [ReportFormScreen]
class ReportFormRoute extends PageRouteInfo<ReportFormRouteArgs> {
  ReportFormRoute({
    required ReportRouteContract contract,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReportFormRoute.name,
         args: ReportFormRouteArgs(contract: contract, key: key),
         initialChildren: children,
       );

  static const String name = 'ReportFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReportFormRouteArgs>();
      return WrappedRoute(
        child: ReportFormScreen(contract: args.contract, key: args.key),
      );
    },
  );
}

class ReportFormRouteArgs {
  const ReportFormRouteArgs({required this.contract, this.key});

  final ReportRouteContract contract;

  final Key? key;

  @override
  String toString() {
    return 'ReportFormRouteArgs{contract: $contract, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReportFormRouteArgs) return false;
    return contract == other.contract && key == other.key;
  }

  @override
  int get hashCode => contract.hashCode ^ key.hashCode;
}
