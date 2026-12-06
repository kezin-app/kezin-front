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
    required String appealCaseId,
    String? subject,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AppealFormRoute.name,
         args: AppealFormRouteArgs(
           appealCaseId: appealCaseId,
           subject: subject,
           key: key,
         ),
         rawPathParams: {'appealCaseId': appealCaseId},
         rawQueryParams: {'subject': subject},
         initialChildren: children,
       );

  static const String name = 'AppealFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<AppealFormRouteArgs>(
        orElse: () => AppealFormRouteArgs(
          appealCaseId: pathParams.getString('appealCaseId'),
          subject: queryParams.optString('subject'),
        ),
      );
      return WrappedRoute(
        child: AppealFormScreen(
          appealCaseId: args.appealCaseId,
          subject: args.subject,
          key: args.key,
        ),
      );
    },
  );
}

class AppealFormRouteArgs {
  const AppealFormRouteArgs({
    required this.appealCaseId,
    this.subject,
    this.key,
  });

  final String appealCaseId;

  final String? subject;

  final Key? key;

  @override
  String toString() {
    return 'AppealFormRouteArgs{appealCaseId: $appealCaseId, subject: $subject, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppealFormRouteArgs) return false;
    return appealCaseId == other.appealCaseId &&
        subject == other.subject &&
        key == other.key;
  }

  @override
  int get hashCode => appealCaseId.hashCode ^ subject.hashCode ^ key.hashCode;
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
         rawPathParams: {'decisionId': decisionId},
         initialChildren: children,
       );

  static const String name = 'AutomatedDecisionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<AutomatedDecisionRouteArgs>(
        orElse: () => AutomatedDecisionRouteArgs(
          decisionId: pathParams.getString('decisionId'),
        ),
      );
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
    required String userId,
    String name = '',
    String? avatarUrl,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         BlockConfirmationRoute.name,
         args: BlockConfirmationRouteArgs(
           userId: userId,
           name: name,
           avatarUrl: avatarUrl,
           key: key,
         ),
         rawPathParams: {'userId': userId},
         rawQueryParams: {'name': name, 'avatarUrl': avatarUrl},
         initialChildren: children,
       );

  static const String name = 'BlockConfirmationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final queryParams = data.queryParams;
      final args = data.argsAs<BlockConfirmationRouteArgs>(
        orElse: () => BlockConfirmationRouteArgs(
          userId: pathParams.getString('userId'),
          name: queryParams.getString('name', ''),
          avatarUrl: queryParams.optString('avatarUrl'),
        ),
      );
      return WrappedRoute(
        child: BlockConfirmationScreen(
          userId: args.userId,
          name: args.name,
          avatarUrl: args.avatarUrl,
          key: args.key,
        ),
      );
    },
  );
}

class BlockConfirmationRouteArgs {
  const BlockConfirmationRouteArgs({
    required this.userId,
    this.name = '',
    this.avatarUrl,
    this.key,
  });

  final String userId;

  final String name;

  final String? avatarUrl;

  final Key? key;

  @override
  String toString() {
    return 'BlockConfirmationRouteArgs{userId: $userId, name: $name, avatarUrl: $avatarUrl, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BlockConfirmationRouteArgs) return false;
    return userId == other.userId &&
        name == other.name &&
        avatarUrl == other.avatarUrl &&
        key == other.key;
  }

  @override
  int get hashCode =>
      userId.hashCode ^ name.hashCode ^ avatarUrl.hashCode ^ key.hashCode;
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
    String? kind,
    String? targetId,
    String? subject,
    String? authorId,
    String? authorName,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         GuestComplaintRoute.name,
         args: GuestComplaintRouteArgs(
           kind: kind,
           targetId: targetId,
           subject: subject,
           authorId: authorId,
           authorName: authorName,
           key: key,
         ),
         rawQueryParams: {
           'kind': kind,
           'targetId': targetId,
           'subject': subject,
           'authorId': authorId,
           'authorName': authorName,
         },
         initialChildren: children,
       );

  static const String name = 'GuestComplaintRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<GuestComplaintRouteArgs>(
        orElse: () => GuestComplaintRouteArgs(
          kind: queryParams.optString('kind'),
          targetId: queryParams.optString('targetId'),
          subject: queryParams.optString('subject'),
          authorId: queryParams.optString('authorId'),
          authorName: queryParams.optString('authorName'),
        ),
      );
      return WrappedRoute(
        child: GuestComplaintScreen(
          kind: args.kind,
          targetId: args.targetId,
          subject: args.subject,
          authorId: args.authorId,
          authorName: args.authorName,
          key: args.key,
        ),
      );
    },
  );
}

class GuestComplaintRouteArgs {
  const GuestComplaintRouteArgs({
    this.kind,
    this.targetId,
    this.subject,
    this.authorId,
    this.authorName,
    this.key,
  });

  final String? kind;

  final String? targetId;

  final String? subject;

  final String? authorId;

  final String? authorName;

  final Key? key;

  @override
  String toString() {
    return 'GuestComplaintRouteArgs{kind: $kind, targetId: $targetId, subject: $subject, authorId: $authorId, authorName: $authorName, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GuestComplaintRouteArgs) return false;
    return kind == other.kind &&
        targetId == other.targetId &&
        subject == other.subject &&
        authorId == other.authorId &&
        authorName == other.authorName &&
        key == other.key;
  }

  @override
  int get hashCode =>
      kind.hashCode ^
      targetId.hashCode ^
      subject.hashCode ^
      authorId.hashCode ^
      authorName.hashCode ^
      key.hashCode;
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
         rawPathParams: {'decisionId': decisionId},
         initialChildren: children,
       );

  static const String name = 'ModerationDecisionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ModerationDecisionRouteArgs>(
        orElse: () => ModerationDecisionRouteArgs(
          decisionId: pathParams.getString('decisionId'),
        ),
      );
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
         rawPathParams: {'caseId': caseId},
         initialChildren: children,
       );

  static const String name = 'ReportCaseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ReportCaseRouteArgs>(
        orElse: () =>
            ReportCaseRouteArgs(caseId: pathParams.getString('caseId')),
      );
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
    String? kind,
    String? targetId,
    String? subject,
    String? authorId,
    String? authorName,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         ReportFormRoute.name,
         args: ReportFormRouteArgs(
           kind: kind,
           targetId: targetId,
           subject: subject,
           authorId: authorId,
           authorName: authorName,
           key: key,
         ),
         rawQueryParams: {
           'kind': kind,
           'targetId': targetId,
           'subject': subject,
           'authorId': authorId,
           'authorName': authorName,
         },
         initialChildren: children,
       );

  static const String name = 'ReportFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<ReportFormRouteArgs>(
        orElse: () => ReportFormRouteArgs(
          kind: queryParams.optString('kind'),
          targetId: queryParams.optString('targetId'),
          subject: queryParams.optString('subject'),
          authorId: queryParams.optString('authorId'),
          authorName: queryParams.optString('authorName'),
        ),
      );
      return WrappedRoute(
        child: ReportFormScreen(
          kind: args.kind,
          targetId: args.targetId,
          subject: args.subject,
          authorId: args.authorId,
          authorName: args.authorName,
          key: args.key,
        ),
      );
    },
  );
}

class ReportFormRouteArgs {
  const ReportFormRouteArgs({
    this.kind,
    this.targetId,
    this.subject,
    this.authorId,
    this.authorName,
    this.key,
  });

  final String? kind;

  final String? targetId;

  final String? subject;

  final String? authorId;

  final String? authorName;

  final Key? key;

  @override
  String toString() {
    return 'ReportFormRouteArgs{kind: $kind, targetId: $targetId, subject: $subject, authorId: $authorId, authorName: $authorName, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReportFormRouteArgs) return false;
    return kind == other.kind &&
        targetId == other.targetId &&
        subject == other.subject &&
        authorId == other.authorId &&
        authorName == other.authorName &&
        key == other.key;
  }

  @override
  int get hashCode =>
      kind.hashCode ^
      targetId.hashCode ^
      subject.hashCode ^
      authorId.hashCode ^
      authorName.hashCode ^
      key.hashCode;
}
