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
/// [AdminAppConfigScreen]
class AdminAppConfigRoute extends PageRouteInfo<void> {
  const AdminAppConfigRoute({List<PageRouteInfo>? children})
    : super(AdminAppConfigRoute.name, initialChildren: children);

  static const String name = 'AdminAppConfigRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminAppConfigScreen());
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

/// generated route for
/// [AdminIncidentScreen]
class AdminIncidentRoute extends PageRouteInfo<AdminIncidentRouteArgs> {
  AdminIncidentRoute({
    required String incidentId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminIncidentRoute.name,
         args: AdminIncidentRouteArgs(incidentId: incidentId, key: key),
         rawPathParams: {'incidentId': incidentId},
         initialChildren: children,
       );

  static const String name = 'AdminIncidentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminIncidentRouteArgs>(
        orElse: () => AdminIncidentRouteArgs(
          incidentId: pathParams.getString('incidentId'),
        ),
      );
      return WrappedRoute(
        child: AdminIncidentScreen(incidentId: args.incidentId, key: args.key),
      );
    },
  );
}

class AdminIncidentRouteArgs {
  const AdminIncidentRouteArgs({required this.incidentId, this.key});

  final String incidentId;

  final Key? key;

  @override
  String toString() {
    return 'AdminIncidentRouteArgs{incidentId: $incidentId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminIncidentRouteArgs) return false;
    return incidentId == other.incidentId && key == other.key;
  }

  @override
  int get hashCode => incidentId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminIncidentsScreen]
class AdminIncidentsRoute extends PageRouteInfo<void> {
  const AdminIncidentsRoute({List<PageRouteInfo>? children})
    : super(AdminIncidentsRoute.name, initialChildren: children);

  static const String name = 'AdminIncidentsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminIncidentsScreen());
    },
  );
}

/// generated route for
/// [AdminLegalDocumentScreen]
class AdminLegalDocumentRoute
    extends PageRouteInfo<AdminLegalDocumentRouteArgs> {
  AdminLegalDocumentRoute({
    required String versionId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AdminLegalDocumentRoute.name,
         args: AdminLegalDocumentRouteArgs(versionId: versionId, key: key),
         rawPathParams: {'versionId': versionId},
         initialChildren: children,
       );

  static const String name = 'AdminLegalDocumentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AdminLegalDocumentRouteArgs>(
        orElse: () => AdminLegalDocumentRouteArgs(
          versionId: pathParams.getString('versionId'),
        ),
      );
      return WrappedRoute(
        child: AdminLegalDocumentScreen(
          versionId: args.versionId,
          key: args.key,
        ),
      );
    },
  );
}

class AdminLegalDocumentRouteArgs {
  const AdminLegalDocumentRouteArgs({required this.versionId, this.key});

  final String versionId;

  final Key? key;

  @override
  String toString() {
    return 'AdminLegalDocumentRouteArgs{versionId: $versionId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminLegalDocumentRouteArgs) return false;
    return versionId == other.versionId && key == other.key;
  }

  @override
  int get hashCode => versionId.hashCode ^ key.hashCode;
}

/// generated route for
/// [AdminLegalDocumentsScreen]
class AdminLegalDocumentsRoute extends PageRouteInfo<void> {
  const AdminLegalDocumentsRoute({List<PageRouteInfo>? children})
    : super(AdminLegalDocumentsRoute.name, initialChildren: children);

  static const String name = 'AdminLegalDocumentsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminLegalDocumentsScreen());
    },
  );
}

/// generated route for
/// [AdminServerConfigScreen]
class AdminServerConfigRoute extends PageRouteInfo<void> {
  const AdminServerConfigRoute({List<PageRouteInfo>? children})
    : super(AdminServerConfigRoute.name, initialChildren: children);

  static const String name = 'AdminServerConfigRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AdminServerConfigScreen());
    },
  );
}
