import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:equatable/equatable.dart';

/// One case in a list (`AdminReportCaseListItem`): a member of a case
/// group or a prior case of a party.
final class CaseListItem extends Equatable {
  const CaseListItem({
    required this.caseId,
    required this.caseNumber,
    required this.kind,
    required this.status,
    required this.targetType,
    required this.targetTitle,
    required this.isBadFaith,
    required this.createdAt,
    required this.dueAt,
    this.caseGroupId,
    this.outcome,
    this.categoryCode,
    this.severity,
    this.reporter,
    this.targetOwner,
  });

  final String caseId;
  final String caseNumber;
  final String? caseGroupId;
  final ReportCaseKind kind;
  final ReportCaseStatus status;
  final CaseOutcome? outcome;

  /// `r1` to `r17`.
  final String? categoryCode;
  final ReportSeverity? severity;
  final ReportTargetType targetType;
  final String targetTitle;
  final CasePerson? reporter;
  final CasePerson? targetOwner;
  final bool isBadFaith;
  final DateTime createdAt;

  /// The case's own legal deadline as the server sent it.
  final DateTime dueAt;

  @override
  List<Object?> get props => [
    caseId,
    caseNumber,
    caseGroupId,
    kind,
    status,
    outcome,
    categoryCode,
    severity,
    targetType,
    targetTitle,
    reporter,
    targetOwner,
    isBadFaith,
    createdAt,
    dueAt,
  ];
}

/// One page of cases.
final class CaseListPage extends Equatable {
  const CaseListPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<CaseListItem> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}

/// What a list of cases is about: the members of a case group, the cases of
/// one party (BRQ-13 S1 step 3, A3, S9 step 2) or the case with one number
/// (S1 step 2). Exactly one is set.
final class CaseListQuery extends Equatable {
  const CaseListQuery.group(String this.caseGroupId)
    : reporterUserId = null,
      targetOwnerUserId = null,
      caseNumber = null;

  const CaseListQuery.reporter(String this.reporterUserId)
    : caseGroupId = null,
      targetOwnerUserId = null,
      caseNumber = null;

  const CaseListQuery.targetOwner(String this.targetOwnerUserId)
    : caseGroupId = null,
      reporterUserId = null,
      caseNumber = null;

  const CaseListQuery.number(String this.caseNumber)
    : caseGroupId = null,
      reporterUserId = null,
      targetOwnerUserId = null;

  final String? caseGroupId;
  final String? reporterUserId;
  final String? targetOwnerUserId;
  final String? caseNumber;

  @override
  List<Object?> get props => [
    caseGroupId,
    reporterUserId,
    targetOwnerUserId,
    caseNumber,
  ];
}
