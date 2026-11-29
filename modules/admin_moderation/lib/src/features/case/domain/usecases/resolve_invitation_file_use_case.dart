import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file_rules.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/invitation_file_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ResolveInvitationFileParams extends Equatable {
  const ResolveInvitationFileParams({
    required this.file,
    required this.decision,
    required this.ruleCode,
    required this.reason,
    required this.days,
    required this.templateId,
  });

  /// The file as the moderator saw it.
  final InvitationFile file;
  final InvitationFileDecision decision;
  final String? ruleCode;
  final String reason;
  final int? days;
  final String? templateId;

  @override
  List<Object?> get props => [
    file,
    decision,
    ruleCode,
    reason,
    days,
    templateId,
  ];
}

/// Decides an invitation file once: "No violation", "Warning" or
/// "Invitation cooldown" (BRQ-13 S9 steps 3 to 5, R15, A25). Support is
/// read-only: with that role (or nobody signed in) it makes no request and
/// fails as forbidden. Before any request it refuses what the server would
/// refuse: a file that is already decided
/// (`ADMIN_REPORT_FILE_ALREADY_DECIDED`), a missing rule or reason
/// (`ADMIN_REPORT_RULE_REQUIRED`), days outside 7 to
/// 30 (`ADMIN_REPORT_DURATION_INVALID`) or a missing template. When the
/// automatic cooldown is already active, "Invitation cooldown" confirms it
/// and sends no days. The replies to the reporters and N11 are the server's.
@lazySingleton
class ResolveInvitationFileUseCase
    extends UseCase<InvitationFile, ResolveInvitationFileParams> {
  ResolveInvitationFileUseCase(this._repository, this._session);

  final InvitationFileRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<InvitationFile> call(ResolveInvitationFileParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final file = params.file;
    if (!file.isOpen) {
      return Left(_failure(source, 409, 'ADMIN_REPORT_FILE_ALREADY_DECIDED'));
    }
    final confirms =
        params.decision == InvitationFileDecision.invitationCooldown &&
        file.activeAutomatedCooldown != null;
    final errors = InvitationFileRules.validate(
      decision: params.decision,
      ruleCode: params.ruleCode,
      reason: params.reason,
      days: params.days,
      templateId: params.templateId,
      confirmsAutomated: confirms,
    );
    if (errors.contains(InvitationFileFieldError.ruleMissing) ||
        errors.contains(InvitationFileFieldError.reasonMissing)) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_RULE_REQUIRED'));
    }
    if (errors.contains(InvitationFileFieldError.daysInvalid)) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_DURATION_INVALID'));
    }
    final templateId = params.templateId;
    if (errors.isNotEmpty || templateId == null) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_TEMPLATE_NOT_FOUND'));
    }
    final isNoViolation = params.decision == InvitationFileDecision.noViolation;
    final result = await _repository.resolve(
      InvitationFileResolution(
        groupId: file.groupId,
        decision: params.decision,
        templateId: templateId,
        ruleCode: isNoViolation ? null : params.ruleCode,
        reason: isNoViolation ? null : params.reason.trim(),
        cooldownDays:
            params.decision == InvitationFileDecision.invitationCooldown &&
                !confirms
            ? params.days
            : null,
      ),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.failure(
            'resolve_invitation_file',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (_) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.success(
            'resolve_invitation_file',
            properties: {'decision': params.decision.name},
          ),
        ),
      ),
    );
    return result;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
