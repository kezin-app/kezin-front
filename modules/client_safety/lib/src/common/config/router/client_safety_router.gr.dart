// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_safety_router.dart';

/// generated route for
/// [AppealFormScreen]
class AppealFormRoute extends PageRouteInfo<AppealFormRouteArgs> {
  AppealFormRoute({
    required AppealRouteContract contract,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AppealFormRoute.name,
         args: AppealFormRouteArgs(contract: contract, key: key),
         initialChildren: children,
       );

  static const String name = 'AppealFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AppealFormRouteArgs>();
      return WrappedRoute(
        child: AppealFormScreen(contract: args.contract, key: args.key),
      );
    },
  );
}

class AppealFormRouteArgs {
  const AppealFormRouteArgs({required this.contract, this.key});

  final AppealRouteContract contract;

  final Key? key;

  @override
  String toString() {
    return 'AppealFormRouteArgs{contract: $contract, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppealFormRouteArgs) return false;
    return contract == other.contract && key == other.key;
  }

  @override
  int get hashCode => contract.hashCode ^ key.hashCode;
}

/// generated route for
/// [AutomatedDecisionScreen]
class AutomatedDecisionRoute extends PageRouteInfo<AutomatedDecisionRouteArgs> {
  AutomatedDecisionRoute({
    required String decisionId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AutomatedDecisionRoute.name,
         args: AutomatedDecisionRouteArgs(decisionId: decisionId, key: key),
         initialChildren: children,
       );

  static const String name = 'AutomatedDecisionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AutomatedDecisionRouteArgs>();
      return WrappedRoute(
        child: AutomatedDecisionScreen(
          decisionId: args.decisionId,
          key: args.key,
        ),
      );
    },
  );
}

class AutomatedDecisionRouteArgs {
  const AutomatedDecisionRouteArgs({required this.decisionId, this.key});

  final String decisionId;

  final Key? key;

  @override
  String toString() {
    return 'AutomatedDecisionRouteArgs{decisionId: $decisionId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AutomatedDecisionRouteArgs) return false;
    return decisionId == other.decisionId && key == other.key;
  }

  @override
  int get hashCode => decisionId.hashCode ^ key.hashCode;
}

/// generated route for
/// [BlockConfirmationScreen]
class BlockConfirmationRoute extends PageRouteInfo<BlockConfirmationRouteArgs> {
  BlockConfirmationRoute({
    required BlockRouteContract contract,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         BlockConfirmationRoute.name,
         args: BlockConfirmationRouteArgs(contract: contract, key: key),
         initialChildren: children,
       );

  static const String name = 'BlockConfirmationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BlockConfirmationRouteArgs>();
      return WrappedRoute(
        child: BlockConfirmationScreen(contract: args.contract, key: args.key),
      );
    },
  );
}

class BlockConfirmationRouteArgs {
  const BlockConfirmationRouteArgs({required this.contract, this.key});

  final BlockRouteContract contract;

  final Key? key;

  @override
  String toString() {
    return 'BlockConfirmationRouteArgs{contract: $contract, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BlockConfirmationRouteArgs) return false;
    return contract == other.contract && key == other.key;
  }

  @override
  int get hashCode => contract.hashCode ^ key.hashCode;
}

/// generated route for
/// [BlockedUsersScreen]
class BlockedUsersRoute extends PageRouteInfo<void> {
  const BlockedUsersRoute({List<PageRouteInfo>? children})
    : super(BlockedUsersRoute.name, initialChildren: children);

  static const String name = 'BlockedUsersRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const BlockedUsersScreen());
    },
  );
}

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
/// [ModerationDecisionScreen]
class ModerationDecisionRoute
    extends PageRouteInfo<ModerationDecisionRouteArgs> {
  ModerationDecisionRoute({
    required String decisionId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ModerationDecisionRoute.name,
         args: ModerationDecisionRouteArgs(decisionId: decisionId, key: key),
         initialChildren: children,
       );

  static const String name = 'ModerationDecisionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ModerationDecisionRouteArgs>();
      return WrappedRoute(
        child: ModerationDecisionScreen(
          decisionId: args.decisionId,
          key: args.key,
        ),
      );
    },
  );
}

class ModerationDecisionRouteArgs {
  const ModerationDecisionRouteArgs({required this.decisionId, this.key});

  final String decisionId;

  final Key? key;

  @override
  String toString() {
    return 'ModerationDecisionRouteArgs{decisionId: $decisionId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ModerationDecisionRouteArgs) return false;
    return decisionId == other.decisionId && key == other.key;
  }

  @override
  int get hashCode => decisionId.hashCode ^ key.hashCode;
}

/// generated route for
/// [ReportCaseScreen]
class ReportCaseRoute extends PageRouteInfo<ReportCaseRouteArgs> {
  ReportCaseRoute({
    required String caseId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReportCaseRoute.name,
         args: ReportCaseRouteArgs(caseId: caseId, key: key),
         initialChildren: children,
       );

  static const String name = 'ReportCaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ReportCaseRouteArgs>();
      return WrappedRoute(
        child: ReportCaseScreen(caseId: args.caseId, key: args.key),
      );
    },
  );
}

class ReportCaseRouteArgs {
  const ReportCaseRouteArgs({required this.caseId, this.key});

  final String caseId;

  final Key? key;

  @override
  String toString() {
    return 'ReportCaseRouteArgs{caseId: $caseId, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReportCaseRouteArgs) return false;
    return caseId == other.caseId && key == other.key;
  }

  @override
  int get hashCode => caseId.hashCode ^ key.hashCode;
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
