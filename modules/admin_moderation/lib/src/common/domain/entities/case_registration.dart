import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:equatable/equatable.dart';

/// What a staff member registers by hand (`AdminReportCaseRegisterRequest`
/// kinds, BRQ-13 4.3, §5; D-21).
enum CaseRegistrationKind {
  /// A complaint a guest sent by e-mail; its 20-day deadline counts from the
  /// receipt time (Q-ADMIN-REPORTS-1).
  guestComplaint,

  /// Something staff found themselves (a suspected minor, BRQ-01 A15); the
  /// case gets no reporter reply (D-21).
  staffReport,
}

/// The limits the form and the use case share.
abstract final class CaseRegistrationRules {
  static const descriptionMinLength = 20;
  static const descriptionMaxLength = 1000;
  static const emailMaxLength = 254;
}

/// A case to register (`admin_reports_register_case`).
final class CaseRegistration extends Equatable {
  const CaseRegistration({
    required this.kind,
    required this.targetType,
    required this.categoryCode,
    required this.description,
    this.reporterEmail,
    this.receivedAt,
    this.targetId,
  });

  final CaseRegistrationKind kind;

  /// The guest's address; required for a guest complaint, ignored for a
  /// staff case.
  final String? reporterEmail;

  /// When the e-mail arrived (not in the future); ignored for a staff case,
  /// which is received now.
  final DateTime? receivedAt;
  final ReportTargetType targetType;

  /// The id of the target; none for the platform.
  final String? targetId;

  /// "R1" to "R17".
  final String? categoryCode;
  final String description;

  @override
  List<Object?> get props => [
    kind,
    reporterEmail,
    receivedAt,
    targetType,
    targetId,
    categoryCode,
    description,
  ];
}

/// A case the server registered, with the deadline it counted (the client
/// counts none, BRQ-13 R1).
final class RegisteredCase extends Equatable {
  const RegisteredCase({
    required this.caseId,
    required this.caseNumber,
    required this.dueAt,
  });

  final String caseId;
  final String caseNumber;

  /// The legal deadline, as the server sent it.
  final DateTime dueAt;

  @override
  List<Object?> get props => [caseId, caseNumber, dueAt];
}
